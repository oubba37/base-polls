// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/// @title BasePolls - On-chain polls for Base/Farcaster miniapp
/// @author ...
/// @notice عقد بسيط لإنشاء تصويتات وإدارة الأصوات على السلسلة
contract BasePolls {
    // أحداث
    event PollCreated(uint256 indexed pollId, string question, address indexed creator);
    event Voted(uint256 indexed pollId, address indexed voter, uint256 optionIndex);
    event PollClosed(uint256 indexed pollId, address indexed closedBy);
// 🧩 تعريف البنية (Struct) التي تمثل تصويت واحد
    struct Poll {
        uint256 id;            // رقم التصويت
        string question;       // السؤال المطروح
        string[] options;      // الخيارات
        uint256 createdAt;     // وقت الإنشاء
        address creator;       // منشئ التصويت
        bool isActive;         // هل التصويت مفتوح أم مغلق
    }

    // 🔢 عدد التصويتات الكلي
    uint256 public pollCount;

    // 🗳️ كل تصويت له رقم ID يخزن بياناته هنا
    mapping(uint256 => Poll) private polls;

    // 📊 عدد الأصوات لكل خيار
    // votes[pollId][optionIndex] => عدد الأصوات
    mapping(uint256 => mapping(uint256 => uint256)) private votes;

    // 🧍‍♂️ لمنع التصويت المكرر: hasVoted[pollId][voter] => true أو false
    mapping(uint256 => mapping(address => bool)) private hasVoted;
// ⚙️ Modifiers للتحقق من الشروط قبل تنفيذ الدوال

    // التحقق من أن التصويت موجود
    modifier pollExists(uint256 _pollId) {
        require(_pollId > 0 && _pollId <= pollCount, "❌ هذا التصويت غير موجود");
        _;
    }

    // التحقق أن المنفذ هو منشئ التصويت
    modifier onlyCreator(uint256 _pollId) {
        require(msg.sender == polls[_pollId].creator, "❌ فقط منشئ التصويت يمكنه تنفيذ هذا الأمر");
        _;
    }

    // التحقق أن التصويت لا يزال مفتوح
    modifier isActive(uint256 _pollId) {
        require(polls[_pollId].isActive, "⚠️ هذا التصويت مغلق");
        _;
    }
/// 🏗️ إنشاء تصويت جديد
    /// @param _question نص السؤال
    /// @param _options قائمة الخيارات (على الأقل خيارين)
    /// @return pollId رقم التصويت الجديد
    function createPoll(string memory _question, string[] memory _options) external returns (uint256 pollId) {
        require(bytes(_question).length > 0, "⚠️ يجب كتابة سؤال");
        require(_options.length >= 2, "⚠️ يجب أن يكون هناك خياران على الأقل");

        pollCount += 1;
        pollId = pollCount;

        Poll storage p = polls[pollId];
        p.id = pollId;
        p.question = _question;
        p.createdAt = block.timestamp;
        p.creator = msg.sender;
        p.isActive = true;

        // نضيف الخيارات واحداً واحداً
        for (uint i = 0; i < _options.length; i++) {
            p.options.push(_options[i]);
        }

        emit PollCreated(pollId, _question, msg.sender);
    }
/// 🗳️ التصويت على خيار داخل تصويت معين
    /// @param _pollId رقم التصويت
    /// @param _optionIndex رقم الخيار (يبدأ من 0)
    function vote(uint256 _pollId, uint256 _optionIndex) 
        external 
        pollExists(_pollId) 
        isActive(_pollId) 
    {
        // منع المستخدم من التصويت مرتين
        require(!hasVoted[_pollId][msg.sender], "⚠️ لقد صوتت بالفعل");
        
        Poll storage p = polls[_pollId];
        
        // التحقق من أن رقم الخيار صحيح
        require(_optionIndex < p.options.length, "❌ رقم الخيار غير صحيح");
        
        // تسجيل التصويت
        hasVoted[_pollId][msg.sender] = true;
        votes[_pollId][_optionIndex] += 1;

        emit Voted(_pollId, msg.sender, _optionIndex);
    }
/// 🔒 إغلاق تصويت (فقط منشئ التصويت يمكنه ذلك)
    /// @param _pollId رقم التصويت
    function closePoll(uint256 _pollId)
        external
        pollExists(_pollId)
        onlyCreator(_pollId)
        isActive(_pollId)
    {
        polls[_pollId].isActive = false;
        emit PollClosed(_pollId, msg.sender);
    }
/// 🧾 عرض قائمة الخيارات لتصويت معين
    /// @param _pollId رقم التصويت
    /// @return مصفوفة من النصوص (الخيارات)
    function getPollOptions(uint256 _pollId)
        external
        view
        pollExists(_pollId)
        returns (string[] memory)
    {
        return polls[_pollId].options;
    }
/// 📊 عرض عدد الأصوات لكل خيار في تصويت معين
    /// @param _pollId رقم التصويت
    /// @return مصفوفة من الأرقام تمثل عدد الأصوات لكل خيار
    function getVotes(uint256 _pollId)
        external
        view
        pollExists(_pollId)
        returns (uint256[] memory)
    {
        Poll storage p = polls[_pollId];
        uint256 len = p.options.length;
        uint256[] memory counts = new uint256[](len);

        for (uint i = 0; i < len; i++) {
            counts[i] = votes[_pollId][i];
        }

        return counts;
    }
/// 📋 عرض تفاصيل أساسية عن تصويت معين
    function getPoll(uint256 _pollId)
        external
        view
        pollExists(_pollId)
        returns (
            uint256 id,
            string memory question,
            uint256 createdAt,
            address creator,
            bool isActive,
            uint256 optionsCount
        )
    {
        Poll storage p = polls[_pollId];
        return (p.id, p.question, p.createdAt, p.creator, p.isActive, p.options.length);
    }
/// ✅ معرفة إن كان عنوان معين قد صوت في تصويت ما
    function hasAddressVoted(uint256 _pollId, address _addr)
        external
        view
        pollExists(_pollId)
        returns (bool)
    {
        return hasVoted[_pollId][_addr];
    }
}
