// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

import {GoodEscrow} from "./goodbuild/GoodEscrow.sol";

contract QuietTrust1383 is GoodEscrow {
    struct Entry {
        uint256 id;
        string title;
        address person;
        uint256 amount;
        uint8 state;
    }

    constructor(IERC20 gd_) GoodEscrow(gd_) {}

    function dashboard(address user) external view returns (uint256[4] memory m, Entry[] memory rows) {
        uint256[] memory mine = this.dealsOf(user);
        uint256 size = mine.length < 8 ? mine.length : 8;
        rows = new Entry[](size);
        uint256 funded;
        for (uint256 i; i < size; ++i) {
            uint256 id = mine[mine.length - 1 - i];
            Deal memory deal = this.getDeal(id);
            if (deal.status == Status.Funded) ++funded;
            string memory title = user == deal.payer ? "You funded this deal" : user == deal.payee ? "Funds held for you" : "You arbitrate this deal";
            rows[i] = Entry(id, title, deal.payee, deal.amount, uint8(deal.status));
        }
        m = [dealCount, funded, mine.length, block.timestamp];
    }
}
