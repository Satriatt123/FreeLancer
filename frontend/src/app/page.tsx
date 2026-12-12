"use client";

import { CreateProjectForm } from "@/components/CreateProjectForm";
import type { Abi } from "viem";
import { formatUnits, parseUnits } from "viem";
import { useAccount, useConnect, useDisconnect, useReadContract, useWaitForTransactionReceipt , useWriteContract } from "wagmi";
import mockUsdcJson from "@/abi/MockUSDC.json";
import { MOCK_USDC_ADDRESS } from "@/lib/contracts";
import { useEffect } from "react";

const mockUsdcAbi = mockUsdcJson as Abi;

export default function Home() {
  const { address, isConnected } = useAccount();
  const { connect, connectors } = useConnect();
  const { disconnect } = useDisconnect();

  const { data: balance, refetch } = useReadContract({
    address: MOCK_USDC_ADDRESS,
    abi: mockUsdcAbi,
    functionName: "balanceOf",
    args: address ? [address] : undefined,
    query: { enabled: isConnected },
  });

  const { writeContract, data: hash, isPending, error } = useWriteContract();
  const { isLoading: isConfirming, isSuccess } = useWaitForTransactionReceipt({ hash });

  useEffect(() => {
    if (isSuccess) refetch();
  }, [isSuccess, refetch]);

  function handleMint() {
    if (!address) return;
    writeContract({
      address: MOCK_USDC_ADDRESS,
      abi: mockUsdcAbi,
      functionName: "mint",
      args: [address, parseUnits("100", 6)],
    });
  }

  return (
    <main className="p-8 space-y-4">
      <h1 className="text-2xl font-bold">FreeLancer Escrow</h1>
  
      {isConnected ? (
        <div className="space-y-2">
          <p>Alamat: {address}</p>
          <p>
          Saldo mUSDC:{" "}
          {typeof balance === "bigint" ? formatUnits(balance, 6) : "0"}
          </p>
          <button onClick={handleMint} disabled={isPending || isConfirming}>
            {isPending || isConfirming ? "Memproses..." : "Mint 100 mUSDC"}
          </button>
          {error && <p className="text-red-500">Gagal: {error.message}</p>}
          <CreateProjectForm />
          <button onClick={() => disconnect()}>Putuskan</button>
        </div>
      ) : (
        <button onClick={() => connect({ connector: connectors[0] })}>
          Hubungkan wallet
        </button>
      )}
    </main>
  );
}