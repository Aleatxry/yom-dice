// deploy Charms แบบ legacy tx (type 0) พร้อม gasPrice จาก eth_gasPrice
// Fluke เป็นคนรันเอง:
//   SIGNER_ADDRESS=0x... METADATA_BASE_URI=https://.../metadata/ \
//     npx hardhat run scripts/deploy.js --network kubTestnet
// SIGNER_ADDRESS คือ address สาธารณะของ wallet signer (ไม่ใช่ private key)
const hre = require("hardhat");
const { ethers, network } = hre;

async function main() {
  const signerAddress = process.env.SIGNER_ADDRESS;
  const baseURI = process.env.METADATA_BASE_URI;
  if (!signerAddress || !ethers.isAddress(signerAddress)) throw new Error("ตั้ง SIGNER_ADDRESS ให้ถูกต้องก่อน");
  if (!baseURI || !baseURI.endsWith("/")) throw new Error("ตั้ง METADATA_BASE_URI ที่ลงท้ายด้วย / ก่อน");

  const [deployer] = await ethers.getSigners();
  if (!deployer) throw new Error("ยังไม่ได้ตั้ง key: npx hardhat vars set DEPLOYER_PRIVATE_KEY");
  if (deployer.address.toLowerCase() === signerAddress.toLowerCase()) {
    throw new Error("deployer กับ signer ต้องเป็นคนละ wallet");
  }

  const { chainId } = await ethers.provider.getNetwork();
  const gasPrice = BigInt(await ethers.provider.send("eth_gasPrice", []));
  const balance = await ethers.provider.getBalance(deployer.address);
  console.log(`network   ${network.name} (chainId ${chainId})`);
  console.log(`deployer  ${deployer.address}  balance ${ethers.formatEther(balance)}`);
  console.log(`signer    ${signerAddress}`);
  console.log(`baseURI   ${baseURI}`);
  console.log(`gasPrice  ${ethers.formatUnits(gasPrice, "gwei")} gwei (legacy)`);

  const Charms = await ethers.getContractFactory("Charms");
  const charms = await Charms.deploy(deployer.address, signerAddress, baseURI, { type: 0, gasPrice });
  const tx = charms.deploymentTransaction();
  console.log(`tx        ${tx.hash}`);
  await charms.waitForDeployment();
  const address = await charms.getAddress();

  const explorer = chainId === 96n ? "https://www.kubscan.com" : "https://testnet.kubscan.com";
  console.log(`\nCharms deployed: ${address}`);
  console.log(`${explorer}/address/${address}`);
  console.log(`${explorer}/tx/${tx.hash}`);
  console.log(
    `\nverify:\nnpx hardhat verify --network ${network.name} ${address} ${deployer.address} ${signerAddress} "${baseURI}"`
  );
}

main().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
