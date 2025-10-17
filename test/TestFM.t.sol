//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {Test} from "../lib/forge-std/src/Test.sol";
import {console} from "../lib/forge-std/src/console.sol";
import {FundMe} from "../src/FundMe.sol";
import {DeployFundMe} from "../script/DeployFM.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    address USER = makeAddr("user");

    modifier funded() {
        vm.prank(USER);
        fundMe.fund{value: 10e18}();
        _;
    }

    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, 10 ether);
    }

    function TestDemo() public {
        
    }

    function testMinUSD () public view {
        assertEq(fundMe.minUSD(), 5e18);
    }

    function testOwner() public view {
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testVersion() public view {
        fundMe.getVersion();
    }

    function testFundFail() public {
        vm.expectRevert();
        fundMe.fund();
    }

    function testFundUpdate() public funded {
        uint256 amountFunded = fundMe.getAddresstoAmountFunded(USER);
        assertEq(amountFunded, 10e18);
    }

    function testAddFunder() public funded{
        address funder = fundMe.getFunder(0);

        assertEq(funder, USER);
    }

    function testOwnerCanWithdraw() public funded {
        vm.expectRevert();
        fundMe.withdraw();
        
    }

    function testWithdraw() public funded{
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingContractBalance = address(fundMe).balance;
        vm.txGasPrice(1);

        uint256 gasStart = gasleft();
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();
        uint256 gasEnd = gasleft();
        uint256 gasUsed = (gasStart - gasEnd)*tx.gasprice;

        console.log(gasUsed);

        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingContractBalance = address(fundMe).balance;

        assertEq(endingContractBalance, 0);
        assertEq(startingContractBalance+startingOwnerBalance, endingOwnerBalance);
    }
}