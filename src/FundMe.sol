// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {PriceConverter} from "./PriceConvert.sol";
import {AggregatorV3Interface} from "lib/chainlink-brownie-contracts/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";


error NotOwner();

contract FundMe {
    AggregatorV3Interface Sprice_feed;
    using PriceConverter for uint256;
    address private immutable i_owner;

    constructor(address priceFeed) {
        Sprice_feed = AggregatorV3Interface(priceFeed);
        i_owner = msg.sender;
    }

    uint256 public constant minUSD = 5e18;
    address[] private s_funders;
    mapping(address funder => uint256 amount) private s_addressToAmount;
    
    function fund() public payable {
        require(PriceConverter.getConversionRate(msg.value, Sprice_feed) > minUSD, "you are poor");
        s_funders.push(msg.sender);
        s_addressToAmount[msg.sender] += msg.value;
    }

    function withdraw() public onlyOwner {
        require(msg.sender == i_owner, "Must be owner");
        uint256 length = s_funders.length;
        for(uint256 i=0; i<length; i++) {
            address funder = s_funders[i];
            s_addressToAmount[funder] = 0;
        }
        //reset array
        s_funders = new address[](0);

        //1
        payable(msg.sender).transfer(address(this).balance);

        //2
        // (bool callSuccess,) = payable(msg.sender).call{value: address(this).balance}("");
        // require(callSuccess, "call failed");

        //3
        // bool sendSuccess = payable(msg.sender).send(address(this).balance);
        // require(sendSuccess, "send failed")
    }

    modifier onlyOwner() {
        // require(msg.sender == i_owner, "Sender is not owner!");
        if(msg.sender != i_owner) {
            revert NotOwner();
        }
        _;
    }

    function getVersion() public view returns(uint256) {
            return Sprice_feed.version();
    }

    uint256 public result;

    receive() external payable {
        result = 1;
        fund();
    }

    fallback() external payable {
        result = 2;
        fund();
    }   



    function getAddresstoAmountFunded(address funder) external view returns(uint256) {
        uint256 amount = s_addressToAmount[funder];
        return amount;
    }

    function getFunder(uint256 index) external view returns (address) {
        return s_funders[index];
    }

    function getOwner() external view returns(address) {
        return i_owner;
    }
}