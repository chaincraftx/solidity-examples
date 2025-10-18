import { network } from "hardhat";

// 部署合约到hardhatMainnet网络, 这是临时本地网络，脚本调用结束则销毁
const { viem } = await network.connect({
  network: "hardhatMainnet",
  //   network: "localhost", // localhost是hardhat的本地网络，需要启动 hardhat节点： npx hardhat node
  chainType: "l1",
});

console.log("Sending transaction using the OP chain type");

const publicClient = await viem.getPublicClient();
const [senderClient] = await viem.getWalletClients();

const calculator = await viem.deployContract("Calculator");
let result = await calculator.read.add([1n, 2n]);
console.log("Result:", result); // 3n

result = await calculator.read.subtract([1n, 2n]);
console.log("Result:", result); // -1n

result = await calculator.read.multiply([1n, 2n]);
console.log("Result:", result); // 2n

result = await calculator.read.divide([1n, 2n]);
console.log("Result:", result); // 0n

result = await calculator.read.power([2n, 3n]);
console.log("Result:", result); // 8n

result = await calculator.read.factorial([3n]);
console.log("Result:", result); // 6n
