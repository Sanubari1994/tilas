// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
interface IERC20 { function transferFrom(address,address,uint256) external returns(bool); function transfer(address,uint256) external returns(bool); }
/// @title WonInvoiceEscrow - UP ID invoice QR escrow with milestone proof on GIWA
/// @notice Payer funds an invoice addressed to a payee UP ID; funds release on milestone proof approval,
///         refund after deadline, or arbiter dispute resolution. QR payload is an EIP-681-style string
///         generated offchain from invoiceId (see docs/QR.md); onchain state is the source of truth.
contract WonInvoiceEscrow {
    enum Status { None, Funded, ProofSubmitted, Released, Refunded, Disputed }
    struct Invoice { address payer; address payee; string upId; uint256 amount; uint64 deadline; Status status; bytes32 proofHash; string proofURI; }
    IERC20 public immutable token; address public immutable arbiter;
    uint256 public nextId=1; mapping(uint256=>Invoice) public invoices; bool private locked;
    event Created(uint256 indexed id,address indexed payer,address indexed payee,string upId,uint256 amount,uint64 deadline);
    event Proof(uint256 indexed id,bytes32 proofHash,string proofURI);
    event Released(uint256 indexed id,uint256 amount); event Refunded(uint256 indexed id,uint256 amount); event Disputed(uint256 indexed id);
    modifier nonReentrant(){ require(!locked,"reentrant"); locked=true; _; locked=false; }
    constructor(address _token,address _arbiter){ require(_token!=address(0)&&_arbiter!=address(0),"zero"); token=IERC20(_token); arbiter=_arbiter; }
    function createInvoice(address payee,string calldata upId,uint256 amount,uint64 deadline) external nonReentrant returns(uint256 id){
        require(payee!=address(0)&&payee!=msg.sender,"payee"); require(amount>0,"amount");
        require(deadline>block.timestamp,"deadline"); require(bytes(upId).length>=3&&bytes(upId).length<=64,"upid");
        id=nextId++; invoices[id]=Invoice(msg.sender,payee,upId,amount,deadline,Status.Funded,bytes32(0),"");
        require(token.transferFrom(msg.sender,address(this),amount),"fund");
        emit Created(id,msg.sender,payee,upId,amount,deadline);
    }
    function submitProof(uint256 id,bytes32 proofHash,string calldata proofURI) external {
        Invoice storage i=invoices[id]; require(i.status==Status.Funded,"status"); require(msg.sender==i.payee,"payee");
        require(proofHash!=bytes32(0),"proof"); i.proofHash=proofHash; i.proofURI=proofURI; i.status=Status.ProofSubmitted; emit Proof(id,proofHash,proofURI);
    }
    function approveAndRelease(uint256 id) external nonReentrant {
        Invoice storage i=invoices[id]; require(i.status==Status.ProofSubmitted,"status"); require(msg.sender==i.payer,"payer");
        i.status=Status.Released; require(token.transfer(i.payee,i.amount),"pay"); emit Released(id,i.amount);
    }
    function refundAfterDeadline(uint256 id) external nonReentrant {
        Invoice storage i=invoices[id]; require(i.status==Status.Funded,"status"); require(msg.sender==i.payer,"payer");
        require(block.timestamp>i.deadline,"early"); i.status=Status.Refunded; require(token.transfer(i.payer,i.amount),"refund"); emit Refunded(id,i.amount);
    }
    function dispute(uint256 id) external { Invoice storage i=invoices[id];
        require(i.status==Status.Funded||i.status==Status.ProofSubmitted,"status");
        require(msg.sender==i.payer||msg.sender==i.payee,"party"); i.status=Status.Disputed; emit Disputed(id); }
    function resolveDispute(uint256 id,bool payPayee) external nonReentrant {
        Invoice storage i=invoices[id]; require(i.status==Status.Disputed,"status"); require(msg.sender==arbiter,"arbiter");
        address to=payPayee?i.payee:i.payer; i.status=payPayee?Status.Released:Status.Refunded;
        require(token.transfer(to,i.amount),"resolve"); if(payPayee) emit Released(id,i.amount); else emit Refunded(id,i.amount);
    }
    function qrPayload(uint256 id) external view returns(string memory){
        Invoice storage i=invoices[id]; require(i.status!=Status.None,"none");
        return string(abi.encodePacked("giwa-wonpay://invoice/",_num(id),"?upid=",i.upId,"&amount=",_num(i.amount)));
    }
    function _num(uint256 v) internal pure returns(string memory){ if(v==0) return "0"; uint256 t=v; uint256 n; while(t>0){n++;t/=10;}
        bytes memory b=new bytes(n); while(v>0){ b[--n]=bytes1(uint8(48+v%10)); v/=10;} return string(b); }
}
