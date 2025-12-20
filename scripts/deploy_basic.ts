import hre from "hardhat";

async function main() {
  console.log("Deploying HelloSolidity...");

  // 使用 Viem 部署合约
  const hello = await hre.viem.deployContract("HelloSolidity", []);

  console.log(`HelloSolidity deployed to: ${hello.address}`);

  // 读取状态
  const message = await hello.read.message();
  console.log(`Current message: ${message}`);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
