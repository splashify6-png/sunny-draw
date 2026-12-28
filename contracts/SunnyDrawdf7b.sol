// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

import {GoodNFT} from "./goodbuild/GoodNFT.sol";

error CredentialIsNonTransferable();

abstract contract CampusCredential is GoodNFT {
    mapping(address => uint256) public credentialOf;

    // owner_ is the person's own wallet, never msg.sender: the daily contract deploys this with CREATE2.
    constructor(string memory name_, string memory symbol_, IERC20 token_, uint256 price_, uint256 cap_, address owner_)
        GoodNFT(name_, symbol_, token_, price_, cap_, 1, "", owner_) {}

    function _update(address to, uint256 id, address auth) internal virtual override returns (address) {
        if (!(_ownerOf(id) == address(0) && to != address(0))) revert CredentialIsNonTransferable();
        address from = super._update(to, id, auth);
        credentialOf[to] = id;
        return from;
    }
}

error EntriesClosed();
error NoPendingDraw();
error OutsideRevealWindow();
error DrawBlockUnavailable();

contract SunnyDrawdf7b is CampusCredential {
    struct Entry {
        uint256 id;
        string title;
        address person;
        uint256 amount;
        uint8 state;
    }

    uint256 public immutable drawBlock;
    uint256 public winningSlip;
    event Drawn(uint256 indexed id, address indexed winner, bytes32 entropy);

    constructor(address owner_) CampusCredential("Sunny Draw", "SLIP", IERC20(address(0)), 0, 500, owner_) {
        drawBlock = block.number + 600;
    }

    function _update(address to, uint256 id, address auth) internal override returns (address) {
        if (block.number >= drawBlock) revert EntriesClosed();
        return super._update(to, id, auth);
    }

    function reveal() external {
        if (!(winningSlip == 0 && totalMinted > 0)) revert NoPendingDraw();
        if (!(block.number > drawBlock && block.number <= drawBlock + 256)) revert OutsideRevealWindow();
        bytes32 entropy = blockhash(drawBlock);
        if (entropy == bytes32(0)) revert DrawBlockUnavailable();
        winningSlip = uint256(keccak256(abi.encode(entropy, address(this)))) % totalMinted + 1;
        emit Drawn(winningSlip, ownerOf(winningSlip), entropy);
    }

    function dashboard(address user) external view returns (uint256[4] memory m, Entry[] memory rows) {
        uint256 flags;
        uint256 id = credentialOf[user];
        bool expired = block.number > drawBlock + 256 && winningSlip == 0;
        if (block.number < drawBlock && id == 0 && totalMinted < maxSupply) flags = 1;
        if (block.number > drawBlock && !expired && winningSlip == 0 && totalMinted > 0) flags = 2;
        m = [totalMinted, drawBlock, block.number, flags];
        bool separateWinner = winningSlip > 0 && winningSlip != id;
        rows = new Entry[]((id == 0 ? 0 : 1) + (separateWinner ? 1 : 0));
        if (id != 0) rows[0] = Entry(id, "Your draw slip", user, 0, id == winningSlip ? 1 : expired ? 2 : 0);
        if (separateWinner) rows[rows.length - 1] = Entry(winningSlip, "Revision pack winner", ownerOf(winningSlip), 0, 1);
    }
}
