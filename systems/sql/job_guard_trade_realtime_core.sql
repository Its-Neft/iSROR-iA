USE [SILKROAD_R_SYSTEMS];
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('dbo._JobGuardConfig', 'U') IS NULL
    THROW 50000, 'Install job_guard_trade_system.sql before job_guard_trade_realtime_core.sql.', 1;
GO

IF OBJECT_ID('dbo.fn_JobGuard_Subnet24', 'FN') IS NULL
    THROW 50001, 'Missing dbo.fn_JobGuard_Subnet24. Install the base Job Guard script first.', 1;
GO

IF OBJECT_ID('dbo.vw_JobGuard_CurrentOnlineSessions', 'V') IS NOT NULL
    DROP VIEW dbo.vw_JobGuard_CurrentOnlineSessions;
GO

CREATE VIEW dbo.vw_JobGuard_CurrentOnlineSessions
AS
SELECT
    s.ID,
    s.CharID,
    s.CharName,
    s.NickName,
    s.WorldID,
    s.JID,
    LTRIM(RTRIM(s.IP)) AS IPAddress,
    CAST(s.HWID AS varchar(256)) AS HWID,
    s.Status,
    s.IsInJobMode,
    s.IsInFW,
    s.IsInSafeZone,
    s.IsInExchangeState,
    s.JobType,
    CASE s.JobType
        WHEN 1 THEN 'Trader'
        WHEN 2 THEN 'Hunter'
        WHEN 3 THEN 'Robber'
        ELSE 'Unknown'
    END AS CurrentJobTypeName,
    s.Region,
    s.UsingBot,
    s.UsingMacro,
    c.CurLevel,
    c.GuildID,
    g.Name AS GuildName,
    acc.StrUserID AS AccountName,
    acc.Email,
    dbo.fn_JobGuard_Subnet24(LTRIM(RTRIM(s.IP))) AS Subnet24
FROM [VanGuard].dbo._GameServerOnlinePlayerStatus s
LEFT JOIN [SILKROAD_R_SHARD].dbo._Char c
    ON c.CharID = s.CharID
LEFT JOIN [SILKROAD_R_SHARD].dbo._Guild g
    ON g.ID = c.GuildID
LEFT JOIN [SILKROAD_R_ACCOUNT].dbo.TB_User acc
    ON acc.JID = s.JID
WHERE s.Status = 1 OR s.IsInJobMode = 1;
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'RealtimeMode') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD RealtimeMode varchar(16) NOT NULL CONSTRAINT DF__JobGuardConfig_RealtimeMode DEFAULT ('CONSERVATIVE');
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'RealtimeDenyAt') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD RealtimeDenyAt varchar(16) NOT NULL CONSTRAINT DF__JobGuardConfig_RealtimeDenyAt DEFAULT ('BLOCK');
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'PreventJobSuitEquip') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD PreventJobSuitEquip bit NOT NULL CONSTRAINT DF__JobGuardConfig_PreventJobSuitEquip DEFAULT (1);
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'PreventJobRegister') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD PreventJobRegister bit NOT NULL CONSTRAINT DF__JobGuardConfig_PreventJobRegister DEFAULT (1);
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'SendPlayerNotice') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD SendPlayerNotice bit NOT NULL CONSTRAINT DF__JobGuardConfig_SendPlayerNotice DEFAULT (1);
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'SendPlayerMessageBox') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD SendPlayerMessageBox bit NOT NULL CONSTRAINT DF__JobGuardConfig_SendPlayerMessageBox DEFAULT (1);
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'PlayerNoticeType') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD PlayerNoticeType tinyint NOT NULL CONSTRAINT DF__JobGuardConfig_PlayerNoticeType DEFAULT (1);
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'PlayerMessageBoxID') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD PlayerMessageBoxID int NOT NULL CONSTRAINT DF__JobGuardConfig_PlayerMessageBoxID DEFAULT (90100);
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'PlayerMessageBoxTimeoutMs') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD PlayerMessageBoxTimeoutMs int NOT NULL CONSTRAINT DF__JobGuardConfig_PlayerMessageBoxTimeoutMs DEFAULT (5000);
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'PlayerMessageBoxTitle') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD PlayerMessageBoxTitle varchar(255) NOT NULL CONSTRAINT DF__JobGuardConfig_PlayerMessageBoxTitle DEFAULT ('UIIT_STT_CONFIRM_BOX');
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'PlayerDenyNoticeTemplate') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD PlayerDenyNoticeTemplate varchar(512) NOT NULL CONSTRAINT DF__JobGuardConfig_PlayerDenyNoticeTemplate DEFAULT ('Job blocked by Job Guard. More than 2 job accounts were detected on your HWID or IP.');
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'PlayerDenyBoxTemplate') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD PlayerDenyBoxTemplate varchar(1024) NOT NULL CONSTRAINT DF__JobGuardConfig_PlayerDenyBoxTemplate DEFAULT ('Job Guard blocked this action because the server detected more than the allowed number of job accounts on your HWID or IP. Contact the staff if this is a mistake.');
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'DiscordEnabled') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD DiscordEnabled bit NOT NULL CONSTRAINT DF__JobGuardConfig_DiscordEnabled DEFAULT (1);
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'QueueDiscordOnWatch') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD QueueDiscordOnWatch bit NOT NULL CONSTRAINT DF__JobGuardConfig_QueueDiscordOnWatch DEFAULT (0);
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'QueueDiscordOnReview') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD QueueDiscordOnReview bit NOT NULL CONSTRAINT DF__JobGuardConfig_QueueDiscordOnReview DEFAULT (1);
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'QueueDiscordOnBlock') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD QueueDiscordOnBlock bit NOT NULL CONSTRAINT DF__JobGuardConfig_QueueDiscordOnBlock DEFAULT (1);
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'ForceLeaveOnEquipViolation') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD ForceLeaveOnEquipViolation bit NOT NULL CONSTRAINT DF__JobGuardConfig_ForceLeaveOnEquipViolation DEFAULT (0);
GO

IF COL_LENGTH('dbo._JobGuardConfig', 'ForceDisconnectOnEquipViolation') IS NULL
    ALTER TABLE dbo._JobGuardConfig ADD ForceDisconnectOnEquipViolation bit NOT NULL CONSTRAINT DF__JobGuardConfig_ForceDisconnectOnEquipViolation DEFAULT (0);
GO

IF OBJECT_ID('dbo._JobGuardRealtimeAudit', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._JobGuardRealtimeAudit (
        AuditID bigint IDENTITY(1,1) PRIMARY KEY,
        EventID uniqueidentifier NOT NULL CONSTRAINT DF__JobGuardRealtimeAudit_EventID DEFAULT (NEWID()),
        EventType varchar(32) NOT NULL,
        RealtimeMode varchar(16) NOT NULL,
        DenyThreshold varchar(16) NOT NULL,
        CharID int NOT NULL,
        JID int NOT NULL,
        CharName varchar(64) NOT NULL,
        AccountName varchar(64) NULL,
        GuildName varchar(64) NULL,
        JobType tinyint NULL,
        JobTypeName varchar(16) NULL,
        IPAddress varchar(64) NOT NULL,
        Subnet24 varchar(32) NULL,
        HWID varchar(256) NOT NULL,
        ExistingJobByHWID int NOT NULL,
        ExistingJobByIP int NOT NULL,
        ExistingJobBySubnet int NOT NULL,
        PredictedJobByHWID int NOT NULL,
        PredictedJobByIP int NOT NULL,
        PredictedJobBySubnet int NOT NULL,
        AccountsSeenOnHWID int NOT NULL,
        AccountsSeenOnIP int NOT NULL,
        RecentHWIDCount int NOT NULL,
        RecentIPCount int NOT NULL,
        RecentSecurityDetections int NOT NULL,
        UsingBot bit NOT NULL,
        UsingMacro bit NOT NULL,
        RiskScore int NOT NULL,
        RiskLevel varchar(16) NOT NULL,
        Enforcement varchar(32) NOT NULL,
        IsAllowed bit NOT NULL,
        PlayerNotice varchar(512) NULL,
        Reasons nvarchar(1000) NULL,
        EventAt datetime NOT NULL CONSTRAINT DF__JobGuardRealtimeAudit_EventAt DEFAULT (GETDATE()),
        CreatedBy varchar(64) NULL
    );

    CREATE INDEX IX__JobGuardRealtimeAudit_Entity
        ON dbo._JobGuardRealtimeAudit (CharID, JID, EventAt DESC);

    CREATE INDEX IX__JobGuardRealtimeAudit_Event
        ON dbo._JobGuardRealtimeAudit (EventType, Enforcement, EventAt DESC);
END;
GO

IF OBJECT_ID('dbo._JobGuardDiscordQueue', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._JobGuardDiscordQueue (
        QueueID bigint IDENTITY(1,1) PRIMARY KEY,
        AuditID bigint NULL,
        EventType varchar(32) NOT NULL,
        RealtimeMode varchar(16) NOT NULL,
        Severity varchar(16) NOT NULL,
        CharID int NOT NULL,
        JID int NOT NULL,
        CharName varchar(64) NOT NULL,
        AccountName varchar(64) NULL,
        GuildName varchar(64) NULL,
        JobType tinyint NULL,
        JobTypeName varchar(16) NULL,
        IPAddress varchar(64) NOT NULL,
        HWID varchar(256) NOT NULL,
        RiskScore int NOT NULL,
        Enforcement varchar(32) NOT NULL,
        Reasons nvarchar(1000) NULL,
        Status varchar(16) NOT NULL CONSTRAINT DF__JobGuardDiscordQueue_Status DEFAULT ('PENDING'),
        AttemptCount int NOT NULL CONSTRAINT DF__JobGuardDiscordQueue_AttemptCount DEFAULT (0),
        LastAttemptAt datetime NULL,
        ProcessedAt datetime NULL,
        LastError nvarchar(1000) NULL,
        CreatedAt datetime NOT NULL CONSTRAINT DF__JobGuardDiscordQueue_CreatedAt DEFAULT (GETDATE())
    );

    CREATE INDEX IX__JobGuardDiscordQueue_Status
        ON dbo._JobGuardDiscordQueue (Status, CreatedAt, QueueID);
END;
GO

IF OBJECT_ID('dbo._JobGuard_DiscordQueue_Dequeue', 'P') IS NOT NULL
    DROP PROCEDURE dbo._JobGuard_DiscordQueue_Dequeue;
GO

CREATE PROCEDURE dbo._JobGuard_DiscordQueue_Dequeue
    @Take int = 10
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH next_items AS (
        SELECT TOP (@Take) QueueID
        FROM dbo._JobGuardDiscordQueue WITH (ROWLOCK, READPAST, UPDLOCK)
        WHERE Status = 'PENDING'
        ORDER BY CreatedAt, QueueID
    )
    UPDATE q
    SET
        Status = 'PROCESSING',
        AttemptCount = AttemptCount + 1,
        LastAttemptAt = GETDATE()
    OUTPUT
        inserted.QueueID,
        inserted.AuditID,
        inserted.EventType,
        inserted.RealtimeMode,
        inserted.Severity,
        inserted.CharID,
        inserted.JID,
        inserted.CharName,
        inserted.AccountName,
        inserted.GuildName,
        inserted.JobType,
        inserted.JobTypeName,
        inserted.IPAddress,
        inserted.HWID,
        inserted.RiskScore,
        inserted.Enforcement,
        inserted.Reasons,
        inserted.AttemptCount,
        inserted.CreatedAt
    FROM dbo._JobGuardDiscordQueue q
    JOIN next_items n
        ON n.QueueID = q.QueueID;
END;
GO

IF OBJECT_ID('dbo._JobGuard_DiscordQueue_MarkDone', 'P') IS NOT NULL
    DROP PROCEDURE dbo._JobGuard_DiscordQueue_MarkDone;
GO

CREATE PROCEDURE dbo._JobGuard_DiscordQueue_MarkDone
    @QueueID bigint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo._JobGuardDiscordQueue
    SET
        Status = 'DONE',
        ProcessedAt = GETDATE(),
        LastError = NULL
    WHERE QueueID = @QueueID;
END;
GO

IF OBJECT_ID('dbo._JobGuard_DiscordQueue_MarkFailed', 'P') IS NOT NULL
    DROP PROCEDURE dbo._JobGuard_DiscordQueue_MarkFailed;
GO

CREATE PROCEDURE dbo._JobGuard_DiscordQueue_MarkFailed
    @QueueID bigint,
    @ErrorMessage nvarchar(1000)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo._JobGuardDiscordQueue
    SET
        Status = CASE WHEN AttemptCount >= 5 THEN 'FAILED' ELSE 'PENDING' END,
        ProcessedAt = CASE WHEN AttemptCount >= 5 THEN GETDATE() ELSE NULL END,
        LastError = LEFT(@ErrorMessage, 1000)
    WHERE QueueID = @QueueID;
END;
GO

IF OBJECT_ID('dbo._JobGuard_CheckRealtimeViolation', 'P') IS NOT NULL
    DROP PROCEDURE dbo._JobGuard_CheckRealtimeViolation;
GO

CREATE PROCEDURE dbo._JobGuard_CheckRealtimeViolation
    @CharID int,
    @JID int = NULL,
    @CharName varchar(64) = NULL,
    @JobType tinyint = NULL,
    @EventType varchar(32) = 'JOB_SUIT_ATTEMPT',
    @RequestedBy varchar(64) = 'SQL',
    @IsAllowed bit OUTPUT,
    @RiskScore int OUTPUT,
    @RiskLevel varchar(16) OUTPUT,
    @Enforcement varchar(32) OUTPUT,
    @Reasons nvarchar(1000) OUTPUT,
    @PlayerNotice varchar(512) OUTPUT,
    @PlayerBoxTitle varchar(255) OUTPUT,
    @PlayerBoxDescription varchar(1024) OUTPUT,
    @AuditID bigint OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RealtimeMode varchar(16) = 'CONSERVATIVE',
        @RealtimeDenyAt varchar(16) = 'BLOCK',
        @MaxAccountsPerHWID int = 2,
        @MaxAccountsPerIP int = 2,
        @MaxAccountsPerSubnet int = 3,
        @HistoryWindowDays int = 7,
        @MaxRecentHWIDsPerJID int = 3,
        @MaxRecentIPsPerJID int = 4,
        @ScoreWatch int = 35,
        @ScoreReview int = 70,
        @ScoreBlock int = 100,
        @PreventJobSuitEquip bit = 1,
        @PreventJobRegister bit = 1,
        @SendPlayerNotice bit = 1,
        @SendPlayerMessageBox bit = 1,
        @PlayerNoticeType tinyint = 1,
        @PlayerMessageBoxTitle varchar(255) = 'UIIT_STT_CONFIRM_BOX',
        @PlayerDenyNoticeTemplate varchar(512) = 'Job blocked by Job Guard.',
        @PlayerDenyBoxTemplate varchar(1024) = 'Job Guard blocked this action.',
        @DiscordEnabled bit = 1,
        @QueueDiscordOnWatch bit = 0,
        @QueueDiscordOnReview bit = 1,
        @QueueDiscordOnBlock bit = 1,
        @CandidateJID int,
        @CandidateCharName varchar(64),
        @CandidateAccountName varchar(64),
        @CandidateGuildName varchar(64),
        @CandidateIPAddress varchar(64),
        @CandidateSubnet24 varchar(32),
        @CandidateHWID varchar(256),
        @CandidateUsingBot bit = 0,
        @CandidateUsingMacro bit = 0,
        @ExistingJobByHWID int = 0,
        @ExistingJobByIP int = 0,
        @ExistingJobBySubnet int = 0,
        @PredictedJobByHWID int = 0,
        @PredictedJobByIP int = 0,
        @PredictedJobBySubnet int = 0,
        @AccountsSeenOnHWID int = 0,
        @AccountsSeenOnIP int = 0,
        @RecentHWIDCount int = 0,
        @RecentIPCount int = 0,
        @RecentSecurityDetections int = 0,
        @IsWhitelisted bit = 0,
        @IsBlockedManual bit = 0,
        @ManualEnforcement varchar(32) = NULL,
        @ManualReason nvarchar(500) = NULL,
        @BaseScore int = 0,
        @ShouldDeny bit = 0,
        @JobTypeName varchar(16) = NULL,
        @ReasonsBase nvarchar(1000) = N'';

    SELECT TOP 1
        @RealtimeMode = RealtimeMode,
        @RealtimeDenyAt = RealtimeDenyAt,
        @MaxAccountsPerHWID = MaxAccountsPerHWID,
        @MaxAccountsPerIP = MaxAccountsPerIP,
        @MaxAccountsPerSubnet = MaxAccountsPerSubnet,
        @HistoryWindowDays = HistoryWindowDays,
        @MaxRecentHWIDsPerJID = MaxRecentHWIDsPerJID,
        @MaxRecentIPsPerJID = MaxRecentIPsPerJID,
        @ScoreWatch = ScoreWatch,
        @ScoreReview = ScoreReview,
        @ScoreBlock = ScoreBlock,
        @PreventJobSuitEquip = PreventJobSuitEquip,
        @PreventJobRegister = PreventJobRegister,
        @SendPlayerNotice = SendPlayerNotice,
        @SendPlayerMessageBox = SendPlayerMessageBox,
        @PlayerNoticeType = PlayerNoticeType,
        @PlayerMessageBoxTitle = PlayerMessageBoxTitle,
        @PlayerDenyNoticeTemplate = PlayerDenyNoticeTemplate,
        @PlayerDenyBoxTemplate = PlayerDenyBoxTemplate,
        @DiscordEnabled = DiscordEnabled,
        @QueueDiscordOnWatch = QueueDiscordOnWatch,
        @QueueDiscordOnReview = QueueDiscordOnReview,
        @QueueDiscordOnBlock = QueueDiscordOnBlock
    FROM dbo._JobGuardConfig
    WHERE IsEnabled = 1
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    SELECT TOP 1
        @CandidateJID = o.JID,
        @CandidateCharName = o.CharName,
        @CandidateAccountName = o.AccountName,
        @CandidateGuildName = o.GuildName,
        @CandidateIPAddress = o.IPAddress,
        @CandidateSubnet24 = o.Subnet24,
        @CandidateHWID = o.HWID,
        @CandidateUsingBot = o.UsingBot,
        @CandidateUsingMacro = o.UsingMacro,
        @JobType = COALESCE(@JobType, o.JobType)
    FROM dbo.vw_JobGuard_CurrentOnlineSessions o
    WHERE o.CharID = @CharID;

    SET @CandidateJID = COALESCE(@CandidateJID, @JID);
    SET @CandidateCharName = COALESCE(@CandidateCharName, @CharName, CAST(@CharID AS varchar(64)));
    SET @CandidateIPAddress = COALESCE(NULLIF(@CandidateIPAddress, ''), 'UNKNOWN');
    SET @CandidateSubnet24 = COALESCE(@CandidateSubnet24, dbo.fn_JobGuard_Subnet24(@CandidateIPAddress));
    SET @CandidateHWID = COALESCE(NULLIF(@CandidateHWID, ''), 'UNKNOWN');

    IF @CandidateJID IS NULL
    BEGIN
        SET @IsAllowed = 1;
        SET @RiskScore = 0;
        SET @RiskLevel = 'LOW';
        SET @Enforcement = 'ALLOW';
        SET @Reasons = N'Candidate was not found in online status.';
        SET @PlayerNotice = NULL;
        SET @PlayerBoxTitle = NULL;
        SET @PlayerBoxDescription = NULL;
        SET @AuditID = NULL;
        RETURN;
    END;

    IF @JobType IS NULL
        SET @JobTypeName = 'Unknown';
    ELSE IF @EventType = 'JOB_REGISTER_ATTEMPT'
        SET @JobTypeName = CASE @JobType
            WHEN 1 THEN 'Hunter'
            WHEN 2 THEN 'Thief'
            WHEN 3 THEN 'Trader'
            ELSE 'Unknown'
        END;
    ELSE
        SET @JobTypeName = CASE @JobType
            WHEN 1 THEN 'Trader'
            WHEN 2 THEN 'Hunter'
            WHEN 3 THEN 'Robber'
            ELSE 'Unknown'
        END;

    SELECT @ExistingJobByHWID = COUNT(*)
    FROM dbo.vw_JobGuard_CurrentJobSessions
    WHERE HWID = @CandidateHWID
      AND CharID <> @CharID;

    SELECT @ExistingJobByIP = COUNT(*)
    FROM dbo.vw_JobGuard_CurrentJobSessions
    WHERE IPAddress = @CandidateIPAddress
      AND CharID <> @CharID;

    SELECT @ExistingJobBySubnet = COUNT(*)
    FROM dbo.vw_JobGuard_CurrentJobSessions
    WHERE Subnet24 = @CandidateSubnet24
      AND CharID <> @CharID;

    SET @PredictedJobByHWID = @ExistingJobByHWID + 1;
    SET @PredictedJobByIP = @ExistingJobByIP + 1;
    SET @PredictedJobBySubnet = @ExistingJobBySubnet + 1;

    SELECT @RecentHWIDCount = COUNT(DISTINCT CAST(HWID AS varchar(256)))
    FROM [VanGuard].dbo._SharedHWIDLogin
    WHERE JID = @CandidateJID
      AND Date >= DATEADD(day, -@HistoryWindowDays, GETDATE());

    SELECT @RecentIPCount = COUNT(DISTINCT LTRIM(RTRIM(CAST(IP AS varchar(64)))))
    FROM [VanGuard].dbo._SharedIPLogin
    WHERE JID = @CandidateJID
      AND Date >= DATEADD(day, -@HistoryWindowDays, GETDATE());

    SELECT @AccountsSeenOnHWID = COUNT(DISTINCT JID)
    FROM [VanGuard].dbo._SharedHWIDLogin
    WHERE CAST(HWID AS varchar(256)) = @CandidateHWID
      AND Date >= DATEADD(day, -@HistoryWindowDays, GETDATE());

    SELECT @AccountsSeenOnIP = COUNT(DISTINCT JID)
    FROM [VanGuard].dbo._SharedIPLogin
    WHERE LTRIM(RTRIM(CAST(IP AS varchar(64)))) = @CandidateIPAddress
      AND Date >= DATEADD(day, -@HistoryWindowDays, GETDATE());

    SELECT @RecentSecurityDetections = COUNT(*)
    FROM dbo._SecurityHWIDIP_Log
    WHERE JID = @CandidateJID
      AND Detected = 1
      AND DateDetected >= DATEADD(day, -@HistoryWindowDays, GETDATE());

    IF EXISTS (
        SELECT 1
        FROM dbo._JobGuardWhitelist
        WHERE IsActive = 1
          AND (ExpiresAt IS NULL OR ExpiresAt > GETDATE())
          AND (
                (ScopeType = 'JID' AND ScopeValue = CAST(@CandidateJID AS varchar(256)))
             OR (ScopeType = 'CharID' AND ScopeValue = CAST(@CharID AS varchar(256)))
             OR (ScopeType = 'HWID' AND ScopeValue = @CandidateHWID)
             OR (ScopeType = 'IP' AND ScopeValue = @CandidateIPAddress)
          )
    )
        SET @IsWhitelisted = 1;

    SELECT TOP 1
        @IsBlockedManual = 1,
        @ManualEnforcement = Enforcement,
        @ManualReason = Reason
    FROM dbo._JobGuardBlockList
    WHERE IsActive = 1
      AND (ExpiresAt IS NULL OR ExpiresAt > GETDATE())
      AND (
            (ScopeType = 'JID' AND ScopeValue = CAST(@CandidateJID AS varchar(256)))
         OR (ScopeType = 'CharID' AND ScopeValue = CAST(@CharID AS varchar(256)))
         OR (ScopeType = 'HWID' AND ScopeValue = @CandidateHWID)
         OR (ScopeType = 'IP' AND ScopeValue = @CandidateIPAddress)
      )
    ORDER BY CreatedAt DESC;

    SET @BaseScore =
        (CASE WHEN @PredictedJobByHWID > @MaxAccountsPerHWID THEN 120 WHEN @PredictedJobByHWID = @MaxAccountsPerHWID THEN 20 ELSE 0 END) +
        (CASE WHEN @PredictedJobByIP > @MaxAccountsPerIP THEN 80 WHEN @PredictedJobByIP = @MaxAccountsPerIP THEN 15 ELSE 0 END) +
        (CASE WHEN @PredictedJobBySubnet > @MaxAccountsPerSubnet THEN 35 ELSE 0 END) +
        (CASE WHEN @RecentHWIDCount > @MaxRecentHWIDsPerJID THEN 25 ELSE 0 END) +
        (CASE WHEN @RecentIPCount > @MaxRecentIPsPerJID THEN 20 ELSE 0 END) +
        (CASE WHEN @AccountsSeenOnHWID > @MaxAccountsPerHWID THEN 30 ELSE 0 END) +
        (CASE WHEN @AccountsSeenOnIP > (@MaxAccountsPerIP + 2) THEN 15 ELSE 0 END) +
        (CASE WHEN @CandidateUsingBot = 1 THEN 40 ELSE 0 END) +
        (CASE WHEN @CandidateUsingMacro = 1 THEN 20 ELSE 0 END) +
        (CASE WHEN @RecentSecurityDetections > 0 THEN CASE WHEN @RecentSecurityDetections * 10 > 30 THEN 30 ELSE @RecentSecurityDetections * 10 END ELSE 0 END);

    SET @ReasonsBase =
        CONCAT(
            CASE WHEN @PredictedJobByHWID > @MaxAccountsPerHWID THEN CONCAT('HWID would reach ', @PredictedJobByHWID, ' jobbers | ') WHEN @PredictedJobByHWID = @MaxAccountsPerHWID THEN CONCAT('HWID at limit (', @PredictedJobByHWID, ') | ') ELSE '' END,
            CASE WHEN @PredictedJobByIP > @MaxAccountsPerIP THEN CONCAT('IP would reach ', @PredictedJobByIP, ' jobbers | ') WHEN @PredictedJobByIP = @MaxAccountsPerIP THEN CONCAT('IP at limit (', @PredictedJobByIP, ') | ') ELSE '' END,
            CASE WHEN @PredictedJobBySubnet > @MaxAccountsPerSubnet THEN CONCAT('Subnet /24 would reach ', @PredictedJobBySubnet, ' jobbers | ') ELSE '' END,
            CASE WHEN @RecentHWIDCount > @MaxRecentHWIDsPerJID THEN CONCAT('JID has ', @RecentHWIDCount, ' recent HWIDs | ') ELSE '' END,
            CASE WHEN @RecentIPCount > @MaxRecentIPsPerJID THEN CONCAT('JID has ', @RecentIPCount, ' recent IPs | ') ELSE '' END,
            CASE WHEN @AccountsSeenOnHWID > @MaxAccountsPerHWID THEN CONCAT('HWID shared by ', @AccountsSeenOnHWID, ' accounts | ') ELSE '' END,
            CASE WHEN @AccountsSeenOnIP > (@MaxAccountsPerIP + 2) THEN CONCAT('IP shared by ', @AccountsSeenOnIP, ' accounts | ') ELSE '' END,
            CASE WHEN @CandidateUsingBot = 1 THEN 'VanGuard UsingBot | ' ELSE '' END,
            CASE WHEN @CandidateUsingMacro = 1 THEN 'VanGuard UsingMacro | ' ELSE '' END,
            CASE WHEN @RecentSecurityDetections > 0 THEN CONCAT('Recent HWID/IP detections: ', @RecentSecurityDetections, ' | ') ELSE '' END
        );

    SET @RiskScore = CASE
        WHEN @IsWhitelisted = 1 THEN 0
        WHEN @IsBlockedManual = 1 THEN @ScoreBlock + 10
        ELSE @BaseScore
    END;

    SET @RiskLevel = CASE
        WHEN @IsWhitelisted = 1 THEN 'LOW'
        WHEN @IsBlockedManual = 1 OR @BaseScore >= @ScoreBlock THEN 'CRITICAL'
        WHEN @BaseScore >= @ScoreReview THEN 'HIGH'
        WHEN @BaseScore >= @ScoreWatch THEN 'MEDIUM'
        ELSE 'LOW'
    END;

    SET @Enforcement = CASE
        WHEN @IsWhitelisted = 1 THEN 'ALLOW'
        WHEN @IsBlockedManual = 1 THEN COALESCE(@ManualEnforcement, 'BLOCK')
        WHEN @BaseScore >= @ScoreBlock THEN 'BLOCK'
        WHEN @BaseScore >= @ScoreReview THEN 'REVIEW'
        WHEN @BaseScore >= @ScoreWatch THEN 'WATCH'
        ELSE 'ALLOW'
    END;

    SET @Reasons = LEFT(
        CONCAT(
            CASE WHEN @IsBlockedManual = 1 THEN CONCAT('Manual block: ', COALESCE(@ManualReason, 'configured'), ' | ') ELSE '' END,
            @ReasonsBase
        ),
        1000
    );

    SET @ShouldDeny = CASE
        WHEN @EventType = 'JOB_SUIT_ATTEMPT' AND @PreventJobSuitEquip = 1 AND (
            (@RealtimeDenyAt = 'WATCH' AND @Enforcement IN ('WATCH', 'REVIEW', 'BLOCK')) OR
            (@RealtimeDenyAt = 'REVIEW' AND @Enforcement IN ('REVIEW', 'BLOCK')) OR
            (@RealtimeDenyAt = 'BLOCK' AND @Enforcement = 'BLOCK')
        ) THEN 1
        WHEN @EventType = 'JOB_REGISTER_ATTEMPT' AND @PreventJobRegister = 1 AND (
            (@RealtimeDenyAt = 'WATCH' AND @Enforcement IN ('WATCH', 'REVIEW', 'BLOCK')) OR
            (@RealtimeDenyAt = 'REVIEW' AND @Enforcement IN ('REVIEW', 'BLOCK')) OR
            (@RealtimeDenyAt = 'BLOCK' AND @Enforcement = 'BLOCK')
        ) THEN 1
        WHEN @EventType = 'JOB_EQUIP_POSTCHECK' AND (
            (@RealtimeDenyAt = 'WATCH' AND @Enforcement IN ('WATCH', 'REVIEW', 'BLOCK')) OR
            (@RealtimeDenyAt = 'REVIEW' AND @Enforcement IN ('REVIEW', 'BLOCK')) OR
            (@RealtimeDenyAt = 'BLOCK' AND @Enforcement = 'BLOCK')
        ) THEN 1
        ELSE 0
    END;

    SET @IsAllowed = CASE WHEN @ShouldDeny = 1 THEN 0 ELSE 1 END;

    SET @PlayerNotice = CASE
        WHEN @IsAllowed = 0 THEN LEFT(
            CONCAT(
                @PlayerDenyNoticeTemplate,
                ' HWID=', @PredictedJobByHWID, '/', @MaxAccountsPerHWID,
                ' IP=', @PredictedJobByIP, '/', @MaxAccountsPerIP,
                ' Subnet=', @PredictedJobBySubnet, '/', @MaxAccountsPerSubnet,
                '.'
            ),
            512
        )
        ELSE NULL
    END;

    SET @PlayerBoxTitle = CASE WHEN @IsAllowed = 0 THEN @PlayerMessageBoxTitle ELSE NULL END;
    SET @PlayerBoxDescription = CASE
        WHEN @IsAllowed = 0 THEN LEFT(
            CONCAT(
                @PlayerDenyBoxTemplate,
                ' Risk=', @RiskScore,
                ' Enforcement=', @Enforcement,
                '.'
            ),
            1024
        )
        ELSE NULL
    END;

    INSERT INTO dbo._JobGuardRealtimeAudit (
        EventType,
        RealtimeMode,
        DenyThreshold,
        CharID,
        JID,
        CharName,
        AccountName,
        GuildName,
        JobType,
        JobTypeName,
        IPAddress,
        Subnet24,
        HWID,
        ExistingJobByHWID,
        ExistingJobByIP,
        ExistingJobBySubnet,
        PredictedJobByHWID,
        PredictedJobByIP,
        PredictedJobBySubnet,
        AccountsSeenOnHWID,
        AccountsSeenOnIP,
        RecentHWIDCount,
        RecentIPCount,
        RecentSecurityDetections,
        UsingBot,
        UsingMacro,
        RiskScore,
        RiskLevel,
        Enforcement,
        IsAllowed,
        PlayerNotice,
        Reasons,
        CreatedBy
    )
    VALUES (
        @EventType,
        @RealtimeMode,
        @RealtimeDenyAt,
        @CharID,
        @CandidateJID,
        @CandidateCharName,
        @CandidateAccountName,
        @CandidateGuildName,
        @JobType,
        @JobTypeName,
        @CandidateIPAddress,
        @CandidateSubnet24,
        @CandidateHWID,
        @ExistingJobByHWID,
        @ExistingJobByIP,
        @ExistingJobBySubnet,
        @PredictedJobByHWID,
        @PredictedJobByIP,
        @PredictedJobBySubnet,
        @AccountsSeenOnHWID,
        @AccountsSeenOnIP,
        @RecentHWIDCount,
        @RecentIPCount,
        @RecentSecurityDetections,
        ISNULL(@CandidateUsingBot, 0),
        ISNULL(@CandidateUsingMacro, 0),
        @RiskScore,
        @RiskLevel,
        @Enforcement,
        @IsAllowed,
        @PlayerNotice,
        @Reasons,
        @RequestedBy
    );

    SET @AuditID = SCOPE_IDENTITY();

    IF @DiscordEnabled = 1
       AND (
            (@Enforcement = 'WATCH' AND @QueueDiscordOnWatch = 1) OR
            (@Enforcement = 'REVIEW' AND @QueueDiscordOnReview = 1) OR
            (@Enforcement = 'BLOCK' AND @QueueDiscordOnBlock = 1)
       )
       AND NOT EXISTS (
            SELECT 1
            FROM dbo._JobGuardDiscordQueue q
            WHERE q.Status IN ('PENDING', 'PROCESSING')
              AND q.CharID = @CharID
              AND q.EventType = @EventType
              AND q.Enforcement = @Enforcement
              AND q.CreatedAt >= DATEADD(second, -30, GETDATE())
       )
    BEGIN
        INSERT INTO dbo._JobGuardDiscordQueue (
            AuditID,
            EventType,
            RealtimeMode,
            Severity,
            CharID,
            JID,
            CharName,
            AccountName,
            GuildName,
            JobType,
            JobTypeName,
            IPAddress,
            HWID,
            RiskScore,
            Enforcement,
            Reasons
        )
        VALUES (
            @AuditID,
            @EventType,
            @RealtimeMode,
            @RiskLevel,
            @CharID,
            @CandidateJID,
            @CandidateCharName,
            @CandidateAccountName,
            @CandidateGuildName,
            @JobType,
            @JobTypeName,
            @CandidateIPAddress,
            @CandidateHWID,
            @RiskScore,
            @Enforcement,
            @Reasons
        );
    END;
END;
GO

/*
Install order:

1. job_guard_trade_system.sql
2. job_guard_trade_realtime_core.sql
3. job_guard_trade_mode_conservative.sql or job_guard_trade_mode_aggressive.sql
*/
