// SPDX-License-Identifier: MIT
pragma solidity ^ 0.8.4;
contract Purchase {
    uint public value;
    address payable public seller;
    address payable public buyer;

    enum State { Create, Locked, Release, Inactive }
    State public state;

    modifier condition(bool condition_) {
        require(condition_);
        _;
    }

    /// Only Buyer can call this function
    error OnlyBuyer();
    /// Only Seller can call this function
    error OnlySeller();
    /// Function cannot be called at current state
    error InvalidState();
    /// Provided Value has to be even
    error ValueNotEven();

    modifier  onlyBuyer() {
        if(msg.sender != buyer) {
            revert OnlyBuyer();
        }
        _;
    }

    modifier  onlySeller() {
        if(msg.sender!=seller) {
            revert OnlySeller();
        }
        _;
    }
    modifier inState(State state_) {
        if(state!=state_) {
            revert InvalidState();
        }
        _;
    }

    event Aborted();
    event PurchaseConfirmed();
    event ItemReceived();
    event SellerRefunded();

    constructor () payable {
        seller = payable(msg.sender);
        value = msg.value/2;
        if((2*value) != msg.value) {
            revert ValueNotEven();
        }
    }

    function abort()
    external 
    onlySeller
    inState(State.Create)
    {
        emit Aborted();
        state = State.Inactive;
        seller.transfer(address(this).balance);
    }

    function confirmPurchase()
    external 
    inState(State.Create)
    condition(msg.value == (2*value))
    payable 
    {
        emit PurchaseConfirmed();
        buyer = payable(msg.sender);
        state = State.Locked;
    }

    function confirmReceived()
    external
    onlyBuyer
    inState(State.Locked)
    {
        emit ItemReceived();

        state = State.Release;
        buyer.transfer(value);
    }

    function refundSeller()
    external
    onlySeller
    inState(State.Release)
    {
        emit SellerRefunded();
        state = State.Inactive;
        seller.transfer(2*value);
    }
}