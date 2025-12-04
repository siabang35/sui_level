/*
/// Module: dasar
module dasar::dasar;
*/

// For Move coding conventions, see
// https://docs.sui.io/concepts/sui-move-concepts/conventions


// module: dasar
// location: sources/dasar.move
module 0x0::dasar {
    use sui::tx_context::TxContext;
    use sui::object::{Self, UID};
    use sui::transfer;

    //
    // Resource Counter untuk Sui harus memiliki field pertama: id: UID
    //
    struct Counter has key {
        id: UID,
        value: u64,
    }

    // Membuat Counter baru — menerima TxContext dan mengembalikan Counter (belum dipublish)
    public fun create(ctx: &mut TxContext, init: u64): Counter {
        Counter {
            id: object::new(ctx),
            value: init,
        }
    }

    // Increment nilai Counter (mutasi langsung pada reference)
    public fun increment(counter: &mut Counter, delta: u64) {
        counter.value = counter.value + delta;
    }

    // Membaca nilai Counter
    public fun read(counter: &Counter): u64 {
        counter.value
    }

    // Transfer Counter (memindahkan ownership object ke recipient)
    // Menerima `counter` dengan ownership (bukan reference) dan recipient address
    public fun transfer_to(counter: Counter, recipient: address) {
        transfer::transfer(counter, recipient);
    }
}
