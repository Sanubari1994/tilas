// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {MockKRW} from "../src/MockKRW.sol";
import {WonInvoiceEscrow} from "../src/WonInvoiceEscrow.sol";
interface Vm { function prank(address) external; function warp(uint256) external; }
contract WonPayTest {
    Vm vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);
    MockKRW krw; WonInvoiceEscrow esc;
    address payer=address(0xA11CE); address payee=address(0xB0B); address arb=address(0xA2B);
    function setUp() public { krw=new MockKRW(); esc=new WonInvoiceEscrow(address(krw),arb);
        vm.prank(payer); krw.faucet(100_000e6); }
    function _create() internal returns(uint256 id){ vm.prank(payer); krw.approve(address(esc),50_000e6);
        vm.prank(payer); id=esc.createInvoice(payee,"sanubari.up",50_000e6,uint64(block.timestamp+7 days)); }
    function testHappyPathRelease() public { uint256 id=_create();
        require(krw.balanceOf(address(esc))==50_000e6,"escrowed");
        vm.prank(payee); esc.submitProof(id,keccak256("milestone-1"),"ipfs://proof");
        vm.prank(payer); esc.approveAndRelease(id);
        require(krw.balanceOf(payee)==50_000e6,"paid"); require(krw.balanceOf(address(esc))==0,"empty"); }
    function testRefundAfterDeadline() public { uint256 id=_create(); vm.warp(block.timestamp+8 days);
        vm.prank(payer); esc.refundAfterDeadline(id); require(krw.balanceOf(payer)==100_000e6,"refunded"); }
    function testEarlyRefundReverts() public { uint256 id=_create(); vm.prank(payer);
        try esc.refundAfterDeadline(id){ revert("should revert"); }catch{} }
    function testStrangerCannotRelease() public { uint256 id=_create();
        vm.prank(payee); esc.submitProof(id,keccak256("p"),"u"); vm.prank(address(0xBAD));
        try esc.approveAndRelease(id){ revert("should revert"); }catch{} }
    function testDoubleReleaseReverts() public { uint256 id=_create();
        vm.prank(payee); esc.submitProof(id,keccak256("p"),"u"); vm.prank(payer); esc.approveAndRelease(id);
        vm.prank(payer); try esc.approveAndRelease(id){ revert("should revert"); }catch{} }
    function testDisputeArbiterPaysPayee() public { uint256 id=_create(); vm.prank(payer); esc.dispute(id);
        vm.prank(arb); esc.resolveDispute(id,true); require(krw.balanceOf(payee)==50_000e6,"arb paid"); }
    function testQrPayload() public { uint256 id=_create(); string memory q=esc.qrPayload(id);
        require(keccak256(bytes(q))==keccak256(bytes("giwa-wonpay://invoice/1?upid=sanubari.up&amount=50000000000")),"qr"); }
    function testZeroAmountReverts() public { vm.prank(payer);
        try esc.createInvoice(payee,"x.up",0,uint64(block.timestamp+1 days)){ revert("should revert"); }catch{} }
}
