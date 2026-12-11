// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ERC1155} from "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {EIP712} from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {Strings} from "@openzeppelin/contracts/utils/Strings.sol";

/// @title Charms: เครื่องราง NFT ของเกม "ทอยชะตา พญายม"
/// @notice Token ID 1–10 = เครื่องราง 10 ชนิด ผู้เล่น mint ได้เมื่อ backend (signer)
///         เล่นซ้ำตรวจผลแล้วว่าชนะพญายมจริง แล้วเซ็นรับรองให้ 1 ใบต่อ 1 รอบ (runId)
/// @dev    คอมไพล์ด้วย evmVersion istanbul เท่านั้น (KUB Mainnet ไม่รับ PUSH0/MCOPY)
contract Charms is ERC1155, Ownable, EIP712 {
    uint256 public constant MIN_TOKEN_ID = 1;
    uint256 public constant MAX_TOKEN_ID = 10;

    bytes32 public constant CLAIM_TYPEHASH =
        keccak256("Claim(address player,bytes32 runId,uint256 tokenId,uint256 score)");

    /// @notice address ของ backend ที่มีสิทธิ์เซ็นรับรองผลชนะ
    address public signer;

    /// @notice runId ที่ mint ไปแล้ว (กัน mint ซ้ำ)
    mapping(bytes32 => bool) public claimed;

    /// @notice แผนสำรอง: ถ้าเปิด จำกัด wallet ละ 1 ชิ้นต่อวัน (นับวันตาม UTC)
    bool public dailyLimitEnabled;

    /// @notice วันล่าสุดที่ wallet นี้ claim (เก็บเป็น day + 1 เพื่อแยกจาก "ไม่เคย claim")
    mapping(address => uint256) public lastClaimDayPlusOne;

    string private _baseURI;

    event Claimed(address indexed player, uint256 indexed tokenId, uint256 score, bytes32 indexed runId);
    event SignerChanged(address indexed previousSigner, address indexed newSigner);
    event BaseURIChanged(string newBaseURI);
    event DailyLimitChanged(bool enabled);

    error InvalidTokenId(uint256 tokenId);
    error AlreadyClaimed(bytes32 runId);
    error InvalidSignature();
    error DailyLimitReached(address player);
    error ZeroAddress();

    constructor(address initialOwner, address initialSigner, string memory baseURI_)
        ERC1155("")
        Ownable(initialOwner)
        EIP712("Charms", "1")
    {
        if (initialSigner == address(0)) revert ZeroAddress();
        signer = initialSigner;
        _baseURI = baseURI_;
        emit SignerChanged(address(0), initialSigner);
    }

    /// @notice ผู้เล่น mint ให้ตัวเอง (ผู้เล่นจ่าย gas เอง)
    /// @param runId   รหัสรอบเล่น (ไม่ซ้ำกัน)
    /// @param tokenId เครื่องรางที่ backend สุ่มให้ (1–10)
    /// @param score   แต้มรวมของรอบ (ไว้ทำตารางอันดับจาก event)
    /// @param sig     ลายเซ็น EIP-712 ของ signer บน Claim(player=msg.sender, runId, tokenId, score)
    function claim(bytes32 runId, uint256 tokenId, uint256 score, bytes calldata sig) external {
        _claim(msg.sender, runId, tokenId, score, sig);
    }

    /// @notice ใครส่งธุรกรรมก็ได้ (เช่น backend จ่าย gas แทนผู้เล่นที่ไม่มี KUB)
    ///         แต่ NFT ไปเข้า `player` ที่อยู่ในลายเซ็นเสมอ คนส่งเปลี่ยนผู้รับไม่ได้
    function claimFor(address player, bytes32 runId, uint256 tokenId, uint256 score, bytes calldata sig)
        external
    {
        if (player == address(0)) revert ZeroAddress();
        _claim(player, runId, tokenId, score, sig);
    }

    function _claim(address player, bytes32 runId, uint256 tokenId, uint256 score, bytes calldata sig) private {
        if (tokenId < MIN_TOKEN_ID || tokenId > MAX_TOKEN_ID) revert InvalidTokenId(tokenId);
        if (claimed[runId]) revert AlreadyClaimed(runId);

        bytes32 digest = _hashTypedDataV4(
            keccak256(abi.encode(CLAIM_TYPEHASH, player, runId, tokenId, score))
        );
        (address recovered, ECDSA.RecoverError err,) = ECDSA.tryRecover(digest, sig);
        if (err != ECDSA.RecoverError.NoError || recovered != signer) revert InvalidSignature();

        if (dailyLimitEnabled) {
            uint256 todayPlusOne = block.timestamp / 1 days + 1;
            if (lastClaimDayPlusOne[player] == todayPlusOne) revert DailyLimitReached(player);
            lastClaimDayPlusOne[player] = todayPlusOne;
        }

        claimed[runId] = true;
        _mint(player, tokenId, 1, "");
        emit Claimed(player, tokenId, score, runId);
    }

    /// @notice ลิงก์ metadata แบบเลขฐานสิบ เช่น {base}3.json (ไม่ใช้ {id} แบบ hex 64 ตัว)
    function uri(uint256 tokenId) public view override returns (string memory) {
        return string.concat(_baseURI, Strings.toString(tokenId), ".json");
    }

    // ───── owner only ─────

    function setSigner(address newSigner) external onlyOwner {
        if (newSigner == address(0)) revert ZeroAddress();
        emit SignerChanged(signer, newSigner);
        signer = newSigner;
    }

    function setBaseURI(string calldata newBaseURI) external onlyOwner {
        _baseURI = newBaseURI;
        emit BaseURIChanged(newBaseURI);
    }

    function setDailyLimit(bool enabled) external onlyOwner {
        dailyLimitEnabled = enabled;
        emit DailyLimitChanged(enabled);
    }
}
