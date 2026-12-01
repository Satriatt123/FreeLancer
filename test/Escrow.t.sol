// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Escrow} from "../src/Escrow.sol";
import {MockUSDC} from "../src/MockUSDC.sol";

contract EscrowTest is Test {
    MockUSDC token;
    Escrow escrow;
    address client = makeAddr("client");
    address freelancer = makeAddr("freelancer");

    function setUp() public {
        token = new MockUSDC();
        escrow = new Escrow(token);
        token.mint(client, 100e6);
    }

    function test_CreateProjectMenyetorDana() public {
        // 1. client memberi izin escrow untuk menarik 50 token
        vm.prank(client);
        token.approve(address(escrow), 50e6);

        // 2. client membuat proyek senilai 50 token
        vm.prank(client);
        escrow.createProject(freelancer, 50e6);

        // 3. cek hasilnya
        assertEq(token.balanceOf(address(escrow)), 50e6);
        assertEq(token.balanceOf(client), 50e6);
        assertEq(escrow.projectCount(), 1);
    }

        // fungsi bantu: client membuat proyek senilai 50 token
    function _buatProyek() internal returns (uint256 id) {
        vm.prank(client);
        token.approve(address(escrow), 50e6);

        vm.prank(client);
        id = escrow.createProject(freelancer, 50e6);
    }

    function test_FreelancerBisaSubmit() public {
        uint256 id = _buatProyek();

        // TODO 1: freelancer memanggil submitWork
        vm.prank(freelancer);
        escrow.submitWork(id);
        // ambil status proyek
        ( , , , Escrow.Status status, ) = escrow.projects(id);

        // TODO 2: cek status sudah Submitted
        assertEq(uint256(status), uint256(Escrow.Status.Submitted));
    }

    function test_RevertJikaBukanFreelancer() public {
        uint256 id = _buatProyek();

        // TODO 3: harapkan gagal dengan pesan error dari require-mu
        vm.expectRevert(bytes("Harus Freelancer"));
        // TODO 4: client (bukan freelancer) mencoba submitWork
        vm.prank(client);
        escrow.submitWork(id);
    }

    function test_ClientBisaApprove() public {
        uint256 id = _buatProyek();

        // TODO 1: freelancer submit
        vm.prank(freelancer);
        escrow.submitWork(id);
        // TODO 2: client approve
        vm.prank(client);
        escrow.approveWork(id);
        // TODO 3: cek saldo freelancer, escrow, dan client
        assertEq(token.balanceOf(freelancer), 50e6);
        assertEq(token.balanceOf(address(escrow)), 0e6);
        assertEq(token.balanceOf(client), 50e6);
    }

    function test_RevertJikaApproveSebelumSubmit() public {
        uint256 id = _buatProyek();

        // TODO 4: harapkan gagal dengan pesan error yang sesuai
        vm.expectRevert(bytes("Harus dalam kondisi Submitted"));
        // TODO 5: client langsung approve tanpa ada submit
        vm.prank(client);
        escrow.approveWork(id);
    }

    function test_ClientBisaRefundSetelahDeadline() public {
        uint256 id = _buatProyek();

        // TODO 1: majukan waktu melewati deadline
        vm.warp(block.timestamp + 7 days + 1);
        // TODO 2: client memanggil refund
        vm.prank(client);
        escrow.refund(id);
        // TODO 3: cek saldo client dan escrow
        assertEq(token.balanceOf(client), 100e6);
        assertEq(token.balanceOf(address(escrow)), 0e6);
    }

    function test_RevertJikaRefundSebelumDeadline() public {
        uint256 id = _buatProyek();

        // TODO 4: harapkan gagal dengan pesan yang sesuai
        vm.expectRevert(bytes("Belum melewati deadline"));
        // TODO 5: client langsung memanggil refund
        vm.prank(client);
        escrow.refund(id);
    }

    function test_FreelancerBisaKlaimSetelahReview() public {
        uint256 id = _buatProyek();

        // TODO 1: freelancer submit
            vm.prank(freelancer);
            escrow.submitWork(id);
        // TODO 2: majukan waktu melewati masa review
            vm.warp(block.timestamp + 3 days + 1);
        // TODO 3: freelancer klaim
            vm.prank(freelancer);
            escrow.claimPayment(id);
        // TODO 4: cek saldo
        assertEq(token.balanceOf(freelancer), 50e6);
        assertEq(token.balanceOf(address(escrow)), 0e6);

        // TODO 5: cek status proyek
        (, , , Escrow.Status status, ) = escrow.projects(id);
        assertEq(uint256(status), uint256(Escrow.Status.Released));
    }

    function test_RevertJikaKlaimSebelumReviewSelesai() public {
        uint256 id = _buatProyek();

        // TODO 6: freelancer submit
        vm.prank(freelancer);
        escrow.submitWork(id);
        // TODO 7: harapkan gagal dengan pesan yang sesuai
        vm.expectRevert("Masa review belum lewat");
        // TODO 8: freelancer langsung klaim
        vm.prank(freelancer);
        escrow.claimPayment(id);
    }
}