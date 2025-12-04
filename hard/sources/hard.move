module 0x0::hard {
    use sui::object;
    use sui::object::UID;
    use sui::transfer;
    use sui::tx_context;
    use sui::tx_context::TxContext;
    use std::string;

// Admin object - only the owner can mint NFTs

struct Admin_rory has key, store {
    id: UID,
    owner:address,
}
// NFT object definition

struct NFT_rory has key, store {
    id: UID,
    name: string::String,
    url: string::String,
    creator: address,

}
// Crete the admin object (shared)

public fun create_admin_rory(ctx: &mut TxContext) {
    let admin = Admin_rory {
        id: object::new(ctx),
        owner: tx_context::sender(ctx),
    };

    transfer::public_share_object(admin);
}

// Mint an NFT (only by admin)

public fun mint(
    admin: &Admin_rory,
    name: string::String,
    url: string::String,
    ctx: &mut TxContext

 ) {
    //only admin owner can mint
    assert!(tx_context::sender(ctx) == admin.owner, 1);

    let nft = NFT_rory {
        id: object::new(ctx),
        name,
        url,
        creator: admin.owner,
    };
    transfer::public_share_object(nft);
}
 //
    // Send NFT to another user
    // Suppress custom transfer linter warning
    //
    #[allow(lint(custom_state_change))]
    public fun send_nft(nft: NFT_rory, recipient: address) {
        transfer::transfer(nft, recipient);
    }
}