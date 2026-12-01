// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract Escrow {
    using SafeERC20 for IERC20;

    enum Status { Funded, Submitted, Released, Refunded, Disputed }

    struct Project {
        address client;
        address freelancer;
        uint256 amount;
        Status status;
        uint256 deadline;
    }

    IERC20 public immutable token;
    address public immutable arbiter;
    uint256 public projectCount;
    uint256 public constant DURATION = 7 days;
    uint256 public constant REVIEW_PERIOD = 3 days;
    mapping(uint256 => Project) public projects;

    event ProjectCreated(uint256 indexed id, address indexed client, address indexed freelancer, uint256 amount);

    constructor(IERC20 _token, address _arbiter) {
        require(_arbiter != address(0), "Address tidak boleh nol");
        token = _token;
        arbiter = _arbiter;
    }

    function createProject(address freelancer, uint256 amount) external returns (uint256 id) {
        require(freelancer != address(0), "Address harus di isi");
        require(amount > 0, "Jumlah harus lebih dari 0");
        id = projectCount; projectCount +=1;
        projects[id] = Project({
            client: (msg.sender),
            freelancer: freelancer,
            amount: amount,
            status: Status.Funded,
            deadline: (block.timestamp + DURATION)
        });
        emit ProjectCreated(id, msg.sender, freelancer, amount);
        token.safeTransferFrom((msg.sender), address(this), amount);
    }

        event WorkSubmitted(uint256 indexed id);

    function submitWork(uint256 id) external {
        Project storage project = projects[id];
            require(msg.sender == project.freelancer, "Harus Freelancer");
            require(project.status == Status.Funded, "Harus dalam kondisi Funded");
            project.deadline = block.timestamp + REVIEW_PERIOD;
            project.status = Status.Submitted;
            emit WorkSubmitted(id);
    }

    event WorkApproved(uint256 indexed id);

    function approveWork(uint256 id) external {
        Project storage project = projects[id];
            require(msg.sender == project.client, "Harus client");
            require(project.status == Status.Submitted, "Harus dalam kondisi Submitted");
            project.status = Status.Released;
            emit WorkApproved(id);
            token.safeTransfer(project.freelancer, project.amount);
    }

        event Refunded(uint256 indexed id);

    function refund(uint256 id) external {
        Project storage project = projects[id];

        // TODO 1: hanya client
            require(msg.sender == project.client, "Harus client");
        // TODO 2: status masih Funded
            require(project.status == Status.Funded, "Status harus Funded");

        // TODO 3: waktu sekarang sudah melewati deadline
            require(block.timestamp > project.deadline, "Belum melewati deadline");
        // TODO 4: ubah status menjadi Refunded
            project.status = Status.Refunded;
        // TODO 5: emit Refunded
            emit Refunded(id);
        // TODO 6: kembalikan dana ke client
            token.safeTransfer(project.client, project.amount);
    }

        event PaymentClaimed(uint256 indexed id);

    function claimPayment(uint256 id) external {
        Project storage project = projects[id];

        // TODO 1: hanya freelancer
            require(msg.sender == project.freelancer, "Harus freelancer");
        // TODO 2: status harus Submitted
            require(project.status == Status.Submitted, "Harus submit");
        // TODO 3: masa review sudah lewat
            require(block.timestamp > project.deadline, "Masa review belum lewat");
        // TODO 4: ubah status menjadi Released
            project.status = Status.Released;
        // TODO 5: emit PaymentClaimed
            emit PaymentClaimed(id);
        // TODO 6: kirim dana ke freelancer
            token.safeTransfer(project.freelancer, project.amount);
    }

        event DisputeRaised(uint256 indexed id);
        event DisputeResolved(uint256 indexed id, bool paidFreelancer);

    function raiseDispute(uint256 id) external {
        Project storage project = projects[id];

        // TODO 1: hanya client
        require(msg.sender == project.client, "Hanya client yang boleh");
        require(project.status == Status.Submitted, "Harus sudah disubmit");
        // TODO 3: masa review BELUM lewat
        require(block.timestamp <= project.deadline, "Masa review lewat");
        // TODO 4: ubah status menjadi Disputed
        project.status = Status.Disputed;
        // TODO 5: emit DisputeRaised
        emit DisputeRaised(id);
    }

    function resolveDispute(uint256 id, bool payFreelancer) external {
        Project storage project = projects[id];

        // TODO 6: hanya arbiter
        require(msg.sender == arbiter, "Harus arbiter");
        // TODO 7: status harus Disputed
        require(project.status == Status.Disputed, "Harus dalam kondisi disputed");
        if (payFreelancer) {
            // TODO 8: status Released, kirim dana ke freelancer
            project.status = Status.Released;
            token.safeTransfer(project.freelancer, project.amount);
        } else {
            // TODO 9: status Refunded, kirim dana ke client
            project.status = Status.Refunded;
            token.safeTransfer(project.client, project.amount);
        }

        // TODO 10: emit DisputeResolved
        emit DisputeResolved(id, payFreelancer);
    }
}