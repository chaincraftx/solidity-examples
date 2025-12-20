import hre from "hardhat";

async function main() {
  console.log("Starting BSC Testnet interaction...");

  // 1. 部署 SimpleVoting
  console.log("Deploying SimpleVoting...");
  const voting = await hre.viem.deployContract("SimpleVoting", []);
  console.log(`SimpleVoting deployed to: ${voting.address}`);

  // 2. 创建提案
  console.log("Creating proposal...");
  // 提案内容 "Buy Bitcoin", 持续 1 天
  await voting.write.createProposal(["Buy Bitcoin", 1n]);
  console.log("Proposal created!");

  // 3. 投票
  console.log("Voting YES...");
  // 投给第 0 号提案，支持 (true)
  await voting.write.vote([0n, true]);
  console.log("Voted successfully!");

  // 4. 查看结果
  const proposal = await voting.read.getProposal([0n]);
  console.log("Proposal Details:", proposal);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
