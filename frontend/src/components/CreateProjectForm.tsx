"use client";

import { useState } from "react";
import { isAddress, parseUnits, type Abi } from "viem";
import { useAccount, usePublicClient, useWriteContract } from "wagmi";
import mockUsdcJson from "@/abi/MockUSDC.json";
import escrowJson from "@/abi/Escrow.json";
import { ESCROW_ADDRESS, MOCK_USDC_ADDRESS } from "@/lib/contracts";

const mockUsdcAbi = mockUsdcJson as Abi;
const escrowAbi = escrowJson as Abi;

type Step = "idle" | "approving" | "creating" | "done";

export function CreateProjectForm() {
  const { isConnected } = useAccount();
  const publicClient = usePublicClient();
  const { writeContractAsync } = useWriteContract();

  const [freelancer, setFreelancer] = useState("");
  const [amount, setAmount] = useState("");
  const [step, setStep] = useState<Step>("idle");
  const [error, setError] = useState("");

  async function handleCreate() {
    setError("");

    if (!isConnected) {
      setError("Harap hubungkan wallet Anda");
      return;
    }
    if (!isAddress(freelancer)) {
      setError("Alamat freelancer tidak valid");
      return;
    }

    const amountNumber = Number(amount);
    if (isNaN(amountNumber) || amountNumber <= 0) {
      setError("Jumlah harus berupa angka lebih dari 0");
      return;
    }

    if (!publicClient) return;
    const value = parseUnits(amount, 6);

    try {
      setStep("approving");
      const approveHash = await writeContractAsync({
        address: MOCK_USDC_ADDRESS,
        abi: mockUsdcAbi,
        functionName: "approve",
        args: [ESCROW_ADDRESS, value],
      });
      await publicClient.waitForTransactionReceipt({ hash: approveHash });

      setStep("creating");
      const createHash = await writeContractAsync({
        address: ESCROW_ADDRESS,
        abi: escrowAbi,
        functionName: "createProject",
        args: [freelancer, value],
      });
      await publicClient.waitForTransactionReceipt({ hash: createHash });

      setStep("done");
    } catch (e) {
      setStep("idle");
      setError(e instanceof Error ? e.message : "Transaksi gagal");
    }
  }

  const sibuk = step === "approving" || step === "creating";

  return (
    <div className="space-y-3">
      <h2 className="text-xl font-semibold">Buat proyek</h2>

      <input
        className="border p-2 w-full"
        placeholder="Alamat freelancer (0x...)"
        value={freelancer}
        onChange={(e) => setFreelancer(e.target.value)}
      />
      <input
        className="border p-2 w-full"
        placeholder="Jumlah mUSDC"
        value={amount}
        onChange={(e) => setAmount(e.target.value)}
      />

      <button onClick={handleCreate} disabled={!isConnected || sibuk}>
        {step === "approving" && "Menyetujui..."}
        {step === "creating" && "Membuat proyek..."}
        {step === "done" && "Proyek dibuat"}
        {step === "idle" && "Buat proyek"}
      </button>

      {step === "done" && <p>Proyek berhasil dibuat.</p>}
      {error && <p className="text-red-500">Gagal: {error}</p>}
    </div>
  );
}