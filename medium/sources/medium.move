module 0x0::medium {
    use sui::object;
    use sui::object::UID;
    use sui::tx_context::TxContext;
    use sui::transfer;
    use std::vector;

    /// Data structure for mobile phone contacts
    struct MobilePhone has key, store {
        id: UID,
        names: vector<vector<u8>>,
        numbers: vector<u64>,
    }

    /// Create a new MobilePhone object and share it
    public fun create(ctx: &mut TxContext) {
        let phone = MobilePhone {
            id: object::new(ctx),
            names: vector::empty<vector<u8>>(),
            numbers: vector::empty<u64>(),
        };

        transfer::public_share_object(phone);
    }

    /// Add a new contact
    public fun add_contact(phone: &mut MobilePhone, name: vector<u8>, number: u64) {
        vector::push_back(&mut phone.names, name);
        vector::push_back(&mut phone.numbers, number);
    }

    /// Get contact by index
    public fun get_contact(phone: &MobilePhone, index: u64): (vector<u8>, u64) {
        let name = *vector::borrow(&phone.names, index);
        let num = *vector::borrow(&phone.numbers, index);
        (name, num)
    }

    /// Update contact number by index
    public fun update_contact(phone: &mut MobilePhone, index: u64, new_number: u64) {
        *vector::borrow_mut(&mut phone.numbers, index) = new_number;
    }

    /// Delete contact by index
    public fun delete_contact(phone: &mut MobilePhone, index: u64) {
        vector::remove(&mut phone.names, index);
        vector::remove(&mut phone.numbers, index);
    }
}
