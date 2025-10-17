// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script, console} from "../lib/forge-std/src/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {DevOpsTools} from "../lib/foundry-devops/src/DevOpsTools.sol";

contract FundFundMe is Script {

    function fundFundMe(address recentContract) public {
        
        FundMe(payable(recentContract)).fund{value: 1 ether}();
        
    }

    function run() external {
        address contractAddress = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        vm.startBroadcast();
        FundFundMe(contractAddress);
        vm.stopBroadcast();
    }
}

contract WithdrawFundMe is Script {

    function withdrawFundMe(address recentContract) public {
        FundMe(payable(recentContract)).withdraw();
    }

    function run() external {
        address contractAddress = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        vm.startBroadcast();
        withdrawFundMe(contractAddress);
        vm.stopBroadcast();
    }
}