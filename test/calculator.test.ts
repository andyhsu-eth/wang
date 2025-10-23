import { expect } from "chai";
import { ethers } from "hardhat";
import { Calculator } from "../typechain-types";

describe("Calculator", function () {
  let calculator: Calculator;

  beforeEach(async () => {
    const Calc = await ethers.getContractFactory("Calculator");
    calculator = (await Calc.deploy()) as Calculator;
    await calculator.deployed();
  });

  it("adds correctly and stores lastResult", async function () {
    const callRes = await calculator.callStatic.add(2, 3);
    expect(callRes).to.equal(ethers.BigNumber.from(5));

    await calculator.add(2, 3);
    expect(await calculator.lastResult()).to.equal(ethers.BigNumber.from(5));
  });

  it("subtracts correctly and stores lastResult", async function () {
    await calculator.sub(10, 4);
    expect(await calculator.lastResult()).to.equal(ethers.BigNumber.from(6));
  });

  it("multiplies correctly and stores lastResult", async function () {
    await calculator.mul(7, 6);
    expect(await calculator.lastResult()).to.equal(ethers.BigNumber.from(42));
  });

  it("divides correctly and stores lastResult", async function () {
    const callRes = await calculator.callStatic.div(9, 3);
    expect(callRes).to.equal(ethers.BigNumber.from(3));

    await calculator.div(9, 3);
    expect(await calculator.lastResult()).to.equal(ethers.BigNumber.from(3));
  });

  it("reverts on division by zero", async function () {
    await expect(calculator.div(1, 0)).to.be.revertedWith("Division by zero");
    await expect(calculator.divPure(1, 0)).to.be.revertedWith("Division by zero");
  });

  it("pure variants do not change lastResult", async function () {
    await calculator.addPure(1, 2); // pure call
    expect(await calculator.lastResult()).to.equal(ethers.BigNumber.from(0));
  });
});