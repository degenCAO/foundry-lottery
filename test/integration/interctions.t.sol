pragma solidity ^0.8.4;

import {Test} from "forge-std/Test.sol";
import {DeployRaffle} from "script/DeployRaffle.s.sol";
import {Raffle} from "src/Raffle.sol";
import {HelperConfig, CodeConst} from "script/HelperConfig.s.sol";
import {console} from "forge-std/console.sol";
import {CreateSubscription, FundSubscription} from "script/Interactions.s.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {IERC20} from "forge-std/interfaces/IERC20.sol";

contract IntegrationTest is Test, CodeConst, FundSubscription {
    Raffle public raffle;
    HelperConfig public helperConfig;

    uint256 entranceFee;
    uint256 interval;
    address vrfCoordinator;
    bytes32 gasLane;
    uint256 subscriptionId;
    uint32 gasLimit;
    address link;

    address public PLAYER = makeAddr("player");
    uint256 public constant STARTING_USER_BALANCE = 10 ether;

    event RaffleEntered(address indexed player);
    event WinnerPicked(address indexed winner);

    function setUp() external {
        DeployRaffle deployer = new DeployRaffle();
        (raffle, helperConfig) = deployer.deployContract();
        vm.deal(PLAYER, STARTING_USER_BALANCE);

        HelperConfig.NetworkConfig memory config = helperConfig.getConfig();
        entranceFee = config.entranceFee;
        interval = config.interval;
        vrfCoordinator = config.vrfCoordinator;
        gasLane = config.gasLane;
        subscriptionId = config.subscriptionId;
        gasLimit = config.gasLimit;
        link = config.link;
    }

    function testSubIdIdValueRepresentsSubscriptionId() public {
        uint256 subId = 0;
        assertEq(helperConfig.getConfig().subscriptionId, subId);
    }

    modifier skipFork() {
        if (block.chainid == LOCAL_CHAIN_ID) {
            return;
        }
        _;
    }

    function testSubscriptionIsGettingFundedWhenCreated() public skipFork {
        uint256 bal = IERC20(link).balanceOf(vrfCoordinator);
        assertEq(uint96(bal), FUND_AMOUNT);
    }

    function testSubscriptionIsCallingFunctionInternallyWithoutTransferOnLocalChain()
        public
    {
        if (block.chainid == LOCAL_CHAIN_ID) {
            uint256 bal = address(vrfCoordinator).balance;
            assertEq(0, bal);
        }
    }
}
