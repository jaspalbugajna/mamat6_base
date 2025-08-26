// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ValyaR6BaseToken {
    string public name = "ValyaR6_base_token";
    string public symbol = "vr6bt";
    uint8 public decimals = 18;
    uint256 public totalSupply;
    address public owner;
    address public taxWallet;
    uint256 public taxPercent = 2;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    constructor(uint256 _supply, address _taxWallet) {
        owner = msg.sender;
        taxWallet = _taxWallet;
        totalSupply = _supply;
        balanceOf[msg.sender] = _supply;
    }

    function setTaxPercent(uint256 _tax) external onlyOwner {
        require(_tax <= 10, "Too high");
        taxPercent = _tax;
    }

    function setTaxWallet(address _wallet) external onlyOwner {
        taxWallet = _wallet;
    }

    function mint(address to, uint256 amount) external onlyOwner {
        totalSupply += amount;
        balanceOf[to] += amount;
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        return true;
    }

    function transfer(address recipient, uint256 amount) external returns (bool) {
        _transfer(msg.sender, recipient, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        require(allowance[from][msg.sender] >= amount, "Allowance too low");
        allowance[from][msg.sender] -= amount;
        _transfer(from, to, amount);
        return true;
    }

    function _transfer(address from, address to, uint256 amount) internal {
        require(balanceOf[from] >= amount, "Insufficient balance");

        uint256 tax = (amount * taxPercent) / 100;
        uint256 net = amount - tax;

        balanceOf[from] -= amount;
        balanceOf[to] += net;
        balanceOf[taxWallet] += tax;
    }
}