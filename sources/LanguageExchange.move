module MyModule::LangExchangeEscrow {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;

    /// Struct representing the escrow agreement between two users
    struct Escrow has key {
        user_a: address,
        user_b: address,
        deposited_a: bool,
        deposited_b: bool,
    }

    /// Create a new escrow between two users
    public fun create_escrow(creator: &signer, user_a: address, user_b: address) {
        let escrow = Escrow {
            user_a,
            user_b,
            deposited_a: false,
            deposited_b: false,
        };
        move_to(creator, escrow);
    }

    /// Allow either user to deposit a fixed amount into escrow
    public fun deposit(user: &signer, escrow_holder: address, amount: u64) acquires Escrow {
        let sender = signer::address_of(user);
        let escrow = borrow_global_mut<Escrow>(escrow_holder);

        assert!(amount == 100, 1); // Fixed deposit

        if (sender == escrow.user_a && !escrow.deposited_a) {
            let coins = coin::withdraw<AptosCoin>(user, amount);
            coin::deposit<AptosCoin>(escrow_holder, coins);
            escrow.deposited_a = true;
        } else if (sender == escrow.user_b && !escrow.deposited_b) {
            let coins = coin::withdraw<AptosCoin>(user, amount);
            coin::deposit<AptosCoin>(escrow_holder, coins);
            escrow.deposited_b = true;
        } else {
            abort 2; // Already deposited or unauthorized
        }
    }
}
