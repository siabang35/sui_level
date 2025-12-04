module 0x0::ultra {

    use sui::tx_context;
    use sui::tx_context::TxContext;
    use sui::object;
    use sui::object::UID;
    use sui::transfer;
    use sui::coin;
    use sui::coin::Coin;
    use sui::sui::SUI;
    use sui::dynamic_field as df;
    use sui::event;
    use std::string;
    use std::option::{Option, some, extract};

    /* ============================
              ERROR CODES
    =============================*/
    const E_NOT_ADMIN: u64 = 1;
    const E_NOT_ON_SALE: u64 = 3;
    const E_BAD_BID: u64 = 4;
    const E_AUCTION_NOT_STARTED: u64 = 5;
    const E_AUCTION_ENDED: u64 = 6;
    const E_NO_WINNER: u64 = 7;


    /* ============================
              EVENTS
       (keep them simple to avoid moving large fields)
    =============================*/
    // I removed the string field here to avoid moving the NFT's name out of the nft
    // object before it's transferred/shared. If you prefer to include name, clone it
    // (if clone is available) before emitting the event.
    struct MintEvent has copy, drop, store { creator: address }
    struct BuyEvent has copy, drop, store { buyer: address, price: u64 }
    struct BidEvent has copy, drop, store { bidder: address, amount: u64 }
    struct AuctionWinEvent has copy, drop, store { winner: address, amount: u64 }


    /* ============================
              ADMIN
    =============================*/
    struct Admin has key, store {
        id: UID,
        owner: address,
    }

    public fun create_admin(ctx: &mut TxContext) {
        let admin = Admin {
            id: object::new(ctx),
            owner: tx_context::sender(ctx),
        };
        transfer::public_share_object(admin);
    }

    fun assert_admin(admin: &Admin, ctx: &TxContext) {
        assert!(tx_context::sender(ctx) == admin.owner, E_NOT_ADMIN);
    }


    /* ============================
              NFT
    =============================*/
    struct UltraNFT has key, store {
        id: UID,
        name: string::String,
        url: string::String,
        royalty_bps: u64,
        creator: address,
        owner: address,
    }


    /* ============================
              MINT NFT
    =============================*/
    public fun mint_nft(
        admin: &Admin,
        name: string::String,
        url: string::String,
        royalty_bps: u64,
        ctx: &mut TxContext,
    ) {
        assert_admin(admin, ctx);

        let nft = UltraNFT {
            id: object::new(ctx),
            name,
            url,
            royalty_bps,
            creator: admin.owner,
            owner: admin.owner,
        };

        // Emit a simple event with the creator (avoids moving nft.name).
        event::emit(MintEvent {
            creator: admin.owner
        });

        transfer::public_share_object(nft);
    }


    /* ============================
              FIXED PRICE SALE
       - Sale now *owns* the UltraNFT object so we don't implicitly copy UID
    =============================*/
    struct Sale has key, store {
        id: UID,
        nft: Option<UltraNFT>,
        seller: address,
        creator: address,
        price: u64,
        active: bool,
    }

    public fun start_sale(
        nft: UltraNFT,
        price: u64,
        ctx: &mut TxContext,
    ) {
        let seller = nft.owner;
        let creator = nft.creator;

        // move the nft into the sale object (no implicit copy of UID)
        let sale = Sale {
            id: object::new(ctx),
            nft: some(nft),
            seller,
            creator,
            price,
            active: true,
        };

        // sale already contains the nft — share the sale object publicly
        transfer::public_share_object(sale);
    }


    public fun buy_nft(
        sale: &mut Sale,
        payment: Coin<SUI>,
        ctx: &mut TxContext,
    ): (UltraNFT, Coin<SUI>) {
        assert!(sale.active, E_NOT_ON_SALE);

        let amount = coin::value(&payment);
        assert!(amount >= sale.price, E_NOT_ON_SALE);

        // royalty in absolute amount from price. your royalty_bps is basis points.
        let royalty = (sale.price * 500) / 10_000; // 5%

        let creator_coin = coin::split(&mut payment, royalty, ctx);
        let seller_coin = coin::split(&mut payment, sale.price - royalty, ctx);

        // pay creator
        transfer::public_transfer(creator_coin, sale.creator);

        // pay seller
        transfer::public_transfer(seller_coin, sale.seller);

        // extract nft
        let nft = extract(&mut sale.nft);

        sale.active = false;

        event::emit(BuyEvent {
            buyer: tx_context::sender(ctx),
            price: sale.price,
        });

        // return nft and remaining payment for composability
        (nft, payment)
    }


    /* ============================
              AUCTION
       - Auction now stores the UltraNFT to avoid copying UID
       - Uses dynamic fields to store the current bid coin
    =============================*/
    struct Auction has key, store {
        id: UID,
        nft: Option<UltraNFT>,
        seller: address,
        creator: address,
        highest_bid: u64,
        highest_bidder: address,
        started: bool,
        ended: bool,
    }

    public fun start_auction(
        nft: UltraNFT,
        ctx: &mut TxContext
    ) {
        let creator = nft.creator;
        let auction = Auction {
            id: object::new(ctx),
            nft: some(nft),
            seller: tx_context::sender(ctx),
            creator,
            highest_bid: 0,
            highest_bidder: @0x0,
            started: true,
            ended: false,
        };

        transfer::public_share_object(auction);
    }


    public fun place_bid(
        auction: &mut Auction,
        payment: Coin<SUI>,
        ctx: &mut TxContext,
    ) {
        assert!(auction.started, E_AUCTION_NOT_STARTED);
        assert!(!auction.ended, E_AUCTION_ENDED);

        let bid_value = coin::value(&payment);
        assert!(bid_value > auction.highest_bid, E_BAD_BID);

        // Refund previous bidder if there is one
        if (df::exists_(&auction.id, b"current_bid")) {
            let prev_bid_coin: Coin<SUI> = df::remove(&mut auction.id, b"current_bid");
            transfer::public_transfer(prev_bid_coin, auction.highest_bidder);
        };

        // Store the new bid
        df::add(&mut auction.id, b"current_bid", payment);
        auction.highest_bid = bid_value;
        auction.highest_bidder = tx_context::sender(ctx);

        event::emit(BidEvent {
            bidder: auction.highest_bidder,
            amount: bid_value,
        });
    }


    public fun end_auction(
        auction: &mut Auction,
        _ctx: &mut TxContext
    ) {
        assert!(auction.started, E_AUCTION_NOT_STARTED);
        assert!(!auction.ended, E_AUCTION_ENDED);

        auction.ended = true;

        assert!(auction.highest_bidder != @0x0, E_NO_WINNER);

        // transfer NFT to winner
        let nft = extract(&mut auction.nft);
        transfer::public_transfer(nft, auction.highest_bidder);

        // transfer winning bid to seller
        let winning_bid_coin: Coin<SUI> = df::remove(&mut auction.id, b"current_bid");
        transfer::public_transfer(winning_bid_coin, auction.seller);

        event::emit(AuctionWinEvent {
            winner: auction.highest_bidder,
            amount: auction.highest_bid,
        });
    }
}
