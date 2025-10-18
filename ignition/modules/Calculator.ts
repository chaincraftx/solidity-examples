import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("CalculatorModule", (m) => {
  // 部署 Calculator 合约
  const calculator = m.contract("Calculator");
  
  // Calculator 是纯计算合约，不需要初始化
  // 如果需要初始化状态，可以使用 m.call()，例如：
  // m.call(calculator, "initialize", [owner, initialValue]);
  
  return { calculator };
});