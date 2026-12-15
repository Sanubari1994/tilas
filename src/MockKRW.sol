// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
/// @notice Testnet-only KRW stablecoin mock (6 decimals like KRW stablecoins). NOT real money.
contract MockKRW {
    string public name="Mock Korean Won"; string public symbol="mKRW"; uint8 public decimals=6;
    uint256 public totalSupply; mapping(address=>uint256) public balanceOf; mapping(address=>mapping(address=>uint256)) public allowance;
    event Transfer(address indexed f,address indexed t,uint256 v); event Approval(address indexed o,address indexed s,uint256 v);
    function faucet(uint256 amount) external { require(amount<=1_000_000e6,"cap"); totalSupply+=amount; balanceOf[msg.sender]+=amount; emit Transfer(address(0),msg.sender,amount); }
    function approve(address s,uint256 v) external returns(bool){ allowance[msg.sender][s]=v; emit Approval(msg.sender,s,v); return true; }
    function transfer(address t,uint256 v) external returns(bool){ _move(msg.sender,t,v); return true; }
    function transferFrom(address f,address t,uint256 v) external returns(bool){
        uint256 a=allowance[f][msg.sender]; require(a>=v,"allowance"); if(a!=type(uint256).max) allowance[f][msg.sender]=a-v; _move(f,t,v); return true; }
    function _move(address f,address t,uint256 v) internal { require(t!=address(0),"zero"); require(balanceOf[f]>=v,"balance"); balanceOf[f]-=v; balanceOf[t]+=v; emit Transfer(f,t,v); }
}
