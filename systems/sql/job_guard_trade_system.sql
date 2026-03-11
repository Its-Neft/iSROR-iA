USE [SILKROAD_R_SYSTEMS];
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('dbo.fn_JobGuard_Subnet24', 'FN') IS NOT NULL
    DROP FUNCTION dbo.fn_JobGuard_Subnet24;
GO

CREATE FUNCTION dbo.fn_JobGuard_Subnet24 (@IPAddress varchar(64))
RETURNS varchar(32)
AS
BEGIN
    DECLARE @result varchar(32) = NULL;
    DECLARE @a varchar(8);
    DECLARE @b varchar(8);
    DECLARE @c varchar(8);

    IF @IPAddress IS NULL OR LEN(LTRIM(RTRIM(@IPAddress))) = 0
        RETURN NULL;

    SET @IPAddress = LTRIM(RTRIM(@IPAddress));

    SELECT
        @a = PARSENAME(@IPAddress, 4),
        @b = PARSENAME(@IPAddress, 3),
        @c = PARSENAME(@IPAddress, 2);

    IF @a IS NOT NULL AND @b IS NOT NULL AND @c IS NOT NULL
        SET @result = CONCAT(@a, '.', @b, '.', @c, '.0/24');

    RETURN @result;
END;
GO

IF OBJECT_ID('dbo.vw_JobGuard_CurrentJobSessions', 'V') IS NOT NULL
    DROP VIEW dbo.vw_JobGuard_CurrentJobSessions;
GO

CREATE VIEW dbo.vw_JobGuard_CurrentJobSessions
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
    END AS JobTypeName,
    s.Region,
    s.Status,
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
WHERE s.IsInJobMode = 1;
GO

IF OBJECT_ID('dbo._JobGuardConfig', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._JobGuardConfig (
        ConfigID int IDENTITY(1,1) PRIMARY KEY,
        IsEnabled bit NOT NULL CONSTRAINT DF__JobGuardConfig_IsEnabled DEFAULT (1),
        MaxAccountsPerHWID int NOT NULL CONSTRAINT DF__JobGuardConfig_MaxAccountsPerHWID DEFAULT (2),
        MaxAccountsPerIP int NOT NULL CONSTRAINT DF__JobGuardConfig_MaxAccountsPerIP DEFAULT (2),
        MaxAccountsPerSubnet int NOT NULL CONSTRAINT DF__JobGuardConfig_MaxAccountsPerSubnet DEFAULT (3),
        HistoryWindowDays int NOT NULL CONSTRAINT DF__JobGuardConfig_HistoryWindowDays DEFAULT (7),
        MaxRecentHWIDsPerJID int NOT NULL CONSTRAINT DF__JobGuardConfig_MaxRecentHWIDsPerJID DEFAULT (3),
        MaxRecentIPsPerJID int NOT NULL CONSTRAINT DF__JobGuardConfig_MaxRecentIPsPerJID DEFAULT (4),
        ScoreWatch int NOT NULL CONSTRAINT DF__JobGuardConfig_ScoreWatch DEFAULT (35),
        ScoreReview int NOT NULL CONSTRAINT DF__JobGuardConfig_ScoreReview DEFAULT (70),
        ScoreBlock int NOT NULL CONSTRAINT DF__JobGuardConfig_ScoreBlock DEFAULT (100),
        QueueReviewActions bit NOT NULL CONSTRAINT DF__JobGuardConfig_QueueReviewActions DEFAULT (0),
        QueueBlockActions bit NOT NULL CONSTRAINT DF__JobGuardConfig_QueueBlockActions DEFAULT (1),
        ExecuteQueuedActions bit NOT NULL CONSTRAINT DF__JobGuardConfig_ExecuteQueuedActions DEFAULT (0),
        ReviewActionType varchar(32) NOT NULL CONSTRAINT DF__JobGuardConfig_ReviewActionType DEFAULT ('NONE'),
        BlockActionType varchar(32) NOT NULL CONSTRAINT DF__JobGuardConfig_BlockActionType DEFAULT ('DISCONNECT_JID'),
        Notes nvarchar(500) NULL,
        CreatedAt datetime NOT NULL CONSTRAINT DF__JobGuardConfig_CreatedAt DEFAULT (GETDATE()),
        UpdatedAt datetime NOT NULL CONSTRAINT DF__JobGuardConfig_UpdatedAt DEFAULT (GETDATE())
    );
END;
GO

IF OBJECT_ID('dbo._JobGuardWhitelist', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._JobGuardWhitelist (
        WhitelistID int IDENTITY(1,1) PRIMARY KEY,
        ScopeType varchar(16) NOT NULL,
        ScopeValue varchar(256) NOT NULL,
        Reason nvarchar(500) NULL,
        ExpiresAt datetime NULL,
        IsActive bit NOT NULL CONSTRAINT DF__JobGuardWhitelist_IsActive DEFAULT (1),
        CreatedAt datetime NOT NULL CONSTRAINT DF__JobGuardWhitelist_CreatedAt DEFAULT (GETDATE()),
        CreatedBy varchar(64) NULL
    );

    CREATE INDEX IX__JobGuardWhitelist_Scope
        ON dbo._JobGuardWhitelist (ScopeType, ScopeValue, IsActive, ExpiresAt);
END;
GO

IF OBJECT_ID('dbo._JobGuardBlockList', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._JobGuardBlockList (
        BlockID int IDENTITY(1,1) PRIMARY KEY,
        ScopeType varchar(16) NOT NULL,
        ScopeValue varchar(256) NOT NULL,
        Enforcement varchar(32) NOT NULL CONSTRAINT DF__JobGuardBlockList_Enforcement DEFAULT ('BLOCK'),
        Reason nvarchar(500) NULL,
        ExpiresAt datetime NULL,
        IsActive bit NOT NULL CONSTRAINT DF__JobGuardBlockList_IsActive DEFAULT (1),
        CreatedAt datetime NOT NULL CONSTRAINT DF__JobGuardBlockList_CreatedAt DEFAULT (GETDATE()),
        CreatedBy varchar(64) NULL
    );

    CREATE INDEX IX__JobGuardBlockList_Scope
        ON dbo._JobGuardBlockList (ScopeType, ScopeValue, IsActive, ExpiresAt);
END;
GO

IF OBJECT_ID('dbo._JobGuardAudit', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._JobGuardAudit (
        AuditID bigint IDENTITY(1,1) PRIMARY KEY,
        AuditBatchID uniqueidentifier NOT NULL,
        CharID int NOT NULL,
        JID int NOT NULL,
        CharName varchar(64) NOT NULL,
        AccountName varchar(64) NULL,
        GuildName varchar(64) NULL,
        JobType tinyint NOT NULL,
        JobTypeName varchar(16) NOT NULL,
        IPAddress varchar(64) NOT NULL,
        Subnet24 varchar(32) NULL,
        HWID varchar(256) NOT NULL,
        CurrentJobByHWID int NOT NULL,
        CurrentJobByIP int NOT NULL,
        CurrentJobBySubnet int NOT NULL,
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
        Reasons nvarchar(1000) NULL,
        EvaluatedAt datetime NOT NULL CONSTRAINT DF__JobGuardAudit_EvaluatedAt DEFAULT (GETDATE()),
        CreatedBy varchar(64) NULL
    );

    CREATE INDEX IX__JobGuardAudit_Batch
        ON dbo._JobGuardAudit (AuditBatchID, Enforcement, RiskScore DESC);

    CREATE INDEX IX__JobGuardAudit_Entity
        ON dbo._JobGuardAudit (JID, CharID, EvaluatedAt DESC);
END;
GO

IF OBJECT_ID('dbo._JobGuardActionQueue', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._JobGuardActionQueue (
        QueueID bigint IDENTITY(1,1) PRIMARY KEY,
        AuditBatchID uniqueidentifier NULL,
        CharID int NOT NULL,
        JID int NOT NULL,
        CharName varchar(64) NOT NULL,
        ActionType varchar(32) NOT NULL,
        ActionParam int NULL,
        Reason nvarchar(1000) NULL,
        RequestedAt datetime NOT NULL CONSTRAINT DF__JobGuardActionQueue_RequestedAt DEFAULT (GETDATE()),
        RequestedBy varchar(64) NULL,
        Status varchar(16) NOT NULL CONSTRAINT DF__JobGuardActionQueue_Status DEFAULT ('PENDING'),
        ProcessedAt datetime NULL,
        ProcessMessage nvarchar(1000) NULL
    );

    CREATE INDEX IX__JobGuardActionQueue_Status
        ON dbo._JobGuardActionQueue (Status, RequestedAt);
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo._JobGuardConfig)
BEGIN
    INSERT INTO dbo._JobGuardConfig (
        MaxAccountsPerHWID,
        MaxAccountsPerIP,
        MaxAccountsPerSubnet,
        HistoryWindowDays,
        MaxRecentHWIDsPerJID,
        MaxRecentIPsPerJID,
        ScoreWatch,
        ScoreReview,
        ScoreBlock,
        QueueReviewActions,
        QueueBlockActions,
        ExecuteQueuedActions,
        ReviewActionType,
        BlockActionType,
        Notes
    )
    VALUES (
        2,
        2,
        3,
        7,
        3,
        4,
        35,
        70,
        100,
        0,
        1,
        0,
        'NONE',
        'DISCONNECT_JID',
        N'Configuracion inicial para limitar mas de 2 jobbers por HWID/IP.'
    );
END;
GO

IF OBJECT_ID('dbo._JobGuard_ProcessActionQueue', 'P') IS NOT NULL
    DROP PROCEDURE dbo._JobGuard_ProcessActionQueue;
GO

CREATE PROCEDURE dbo._JobGuard_ProcessActionQueue
    @RequestedBy varchar(64) = 'SQL'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @QueueID bigint,
        @CharID int,
        @JID int,
        @ActionType varchar(32),
        @ActionParam int;

    DECLARE action_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT QueueID, CharID, JID, ActionType, ActionParam
        FROM dbo._JobGuardActionQueue
        WHERE Status = 'PENDING'
        ORDER BY RequestedAt, QueueID;

    OPEN action_cursor;
    FETCH NEXT FROM action_cursor INTO @QueueID, @CharID, @JID, @ActionType, @ActionParam;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        BEGIN TRY
            IF @ActionType = 'DISCONNECT_JID'
                EXEC [VanGuard].dbo._ShardManagerDisconnectPlayerByJID @JID = @JID;
            ELSE IF @ActionType = 'DISCONNECT_CHAR'
                EXEC [VanGuard].dbo._ShardManagerDisconnectPlayer @CharID = @CharID;
            ELSE IF @ActionType = 'LEAVE_JOB'
                EXEC [SILKROAD_R_SHARD].dbo._ShardManagerOnLeaveJob @CharID = @CharID;
            ELSE IF @ActionType = 'BAN_ACTION'
                EXEC [VanGuard].dbo._ShardManagerBanActions @CharID = @CharID, @Type = ISNULL(@ActionParam, 1);

            UPDATE dbo._JobGuardActionQueue
            SET
                Status = 'DONE',
                ProcessedAt = GETDATE(),
                ProcessMessage = CONCAT('Procesado por ', @RequestedBy, ' con accion ', @ActionType)
            WHERE QueueID = @QueueID;
        END TRY
        BEGIN CATCH
            UPDATE dbo._JobGuardActionQueue
            SET
                Status = 'FAILED',
                ProcessedAt = GETDATE(),
                ProcessMessage = ERROR_MESSAGE()
            WHERE QueueID = @QueueID;
        END CATCH;

        FETCH NEXT FROM action_cursor INTO @QueueID, @CharID, @JID, @ActionType, @ActionParam;
    END;

    CLOSE action_cursor;
    DEALLOCATE action_cursor;
END;
GO

IF OBJECT_ID('dbo._JobGuard_Dashboard', 'P') IS NOT NULL
    DROP PROCEDURE dbo._JobGuard_Dashboard;
GO

CREATE PROCEDURE dbo._JobGuard_Dashboard
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @LastBatch uniqueidentifier;

    SELECT TOP 1 @LastBatch = AuditBatchID
    FROM dbo._JobGuardAudit
    ORDER BY EvaluatedAt DESC, AuditID DESC;

    SELECT
        GETDATE() AS QueriedAt,
        (SELECT COUNT(*) FROM dbo.vw_JobGuard_CurrentJobSessions) AS CurrentJobCharacters,
        (SELECT COUNT(DISTINCT JID) FROM dbo.vw_JobGuard_CurrentJobSessions) AS CurrentJobAccounts,
        (SELECT COUNT(*) FROM dbo._JobGuardActionQueue WHERE Status = 'PENDING') AS PendingActions,
        (SELECT COUNT(*) FROM dbo._JobGuardActionQueue WHERE Status = 'FAILED') AS FailedActions,
        @LastBatch AS LastAuditBatchID;

    IF @LastBatch IS NOT NULL
    BEGIN
        SELECT
            Enforcement,
            COUNT(*) AS Total,
            MAX(RiskScore) AS MaxRiskScore
        FROM dbo._JobGuardAudit
        WHERE AuditBatchID = @LastBatch
        GROUP BY Enforcement
        ORDER BY Total DESC;

        SELECT TOP 25
            CharName,
            AccountName,
            GuildName,
            JobTypeName,
            IPAddress,
            HWID,
            RiskScore,
            RiskLevel,
            Enforcement,
            Reasons,
            EvaluatedAt
        FROM dbo._JobGuardAudit
        WHERE AuditBatchID = @LastBatch
        ORDER BY RiskScore DESC, CharName ASC;
    END;
END;
GO

IF OBJECT_ID('dbo._JobGuard_Evaluate', 'P') IS NOT NULL
    DROP PROCEDURE dbo._JobGuard_Evaluate;
GO

CREATE PROCEDURE dbo._JobGuard_Evaluate
    @RequestedBy varchar(64) = 'SQL',
    @QueueActions bit = 1
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @AuditBatchID uniqueidentifier = NEWID(),
        @MaxAccountsPerHWID int,
        @MaxAccountsPerIP int,
        @MaxAccountsPerSubnet int,
        @HistoryWindowDays int,
        @MaxRecentHWIDsPerJID int,
        @MaxRecentIPsPerJID int,
        @ScoreWatch int,
        @ScoreReview int,
        @ScoreBlock int,
        @QueueReviewActions bit,
        @QueueBlockActions bit,
        @ExecuteQueuedActions bit,
        @ReviewActionType varchar(32),
        @BlockActionType varchar(32);

    SELECT TOP 1
        @MaxAccountsPerHWID = MaxAccountsPerHWID,
        @MaxAccountsPerIP = MaxAccountsPerIP,
        @MaxAccountsPerSubnet = MaxAccountsPerSubnet,
        @HistoryWindowDays = HistoryWindowDays,
        @MaxRecentHWIDsPerJID = MaxRecentHWIDsPerJID,
        @MaxRecentIPsPerJID = MaxRecentIPsPerJID,
        @ScoreWatch = ScoreWatch,
        @ScoreReview = ScoreReview,
        @ScoreBlock = ScoreBlock,
        @QueueReviewActions = QueueReviewActions,
        @QueueBlockActions = QueueBlockActions,
        @ExecuteQueuedActions = ExecuteQueuedActions,
        @ReviewActionType = ReviewActionType,
        @BlockActionType = BlockActionType
    FROM dbo._JobGuardConfig
    WHERE IsEnabled = 1
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    ;WITH current_job AS (
        SELECT *
        FROM dbo.vw_JobGuard_CurrentJobSessions
    ),
    hwid_now AS (
        SELECT HWID, COUNT(*) AS CurrentJobByHWID
        FROM current_job
        GROUP BY HWID
    ),
    ip_now AS (
        SELECT IPAddress, COUNT(*) AS CurrentJobByIP
        FROM current_job
        GROUP BY IPAddress
    ),
    subnet_now AS (
        SELECT Subnet24, COUNT(*) AS CurrentJobBySubnet
        FROM current_job
        GROUP BY Subnet24
    ),
    hwid_recent AS (
        SELECT JID, COUNT(DISTINCT CAST(HWID AS varchar(256))) AS RecentHWIDCount
        FROM [VanGuard].dbo._SharedHWIDLogin
        WHERE Date >= DATEADD(day, -@HistoryWindowDays, GETDATE())
        GROUP BY JID
    ),
    ip_recent AS (
        SELECT JID, COUNT(DISTINCT LTRIM(RTRIM(CAST(IP AS varchar(64))))) AS RecentIPCount
        FROM [VanGuard].dbo._SharedIPLogin
        WHERE Date >= DATEADD(day, -@HistoryWindowDays, GETDATE())
        GROUP BY JID
    ),
    hwid_accounts AS (
        SELECT c.JID, COUNT(DISTINCT h.JID) AS AccountsSeenOnHWID
        FROM current_job c
        JOIN [VanGuard].dbo._SharedHWIDLogin h
            ON h.HWID = c.HWID
           AND h.Date >= DATEADD(day, -@HistoryWindowDays, GETDATE())
        GROUP BY c.JID
    ),
    ip_accounts AS (
        SELECT c.JID, COUNT(DISTINCT i.JID) AS AccountsSeenOnIP
        FROM current_job c
        JOIN [VanGuard].dbo._SharedIPLogin i
            ON LTRIM(RTRIM(CAST(i.IP AS varchar(64)))) = c.IPAddress
           AND i.Date >= DATEADD(day, -@HistoryWindowDays, GETDATE())
        GROUP BY c.JID
    ),
    security_recent AS (
        SELECT JID, COUNT(*) AS RecentSecurityDetections
        FROM dbo._SecurityHWIDIP_Log
        WHERE Detected = 1
          AND DateDetected >= DATEADD(day, -@HistoryWindowDays, GETDATE())
        GROUP BY JID
    ),
    whitelist AS (
        SELECT ScopeType, ScopeValue
        FROM dbo._JobGuardWhitelist
        WHERE IsActive = 1
          AND (ExpiresAt IS NULL OR ExpiresAt > GETDATE())
    ),
    blocklist AS (
        SELECT ScopeType, ScopeValue, Enforcement, Reason
        FROM dbo._JobGuardBlockList
        WHERE IsActive = 1
          AND (ExpiresAt IS NULL OR ExpiresAt > GETDATE())
    ),
    prepared AS (
        SELECT
            c.CharID,
            c.JID,
            c.CharName,
            c.AccountName,
            c.GuildName,
            c.JobType,
            c.JobTypeName,
            c.IPAddress,
            c.Subnet24,
            c.HWID,
            ISNULL(hn.CurrentJobByHWID, 0) AS CurrentJobByHWID,
            ISNULL(inn.CurrentJobByIP, 0) AS CurrentJobByIP,
            ISNULL(sn.CurrentJobBySubnet, 0) AS CurrentJobBySubnet,
            ISNULL(ha.AccountsSeenOnHWID, 0) AS AccountsSeenOnHWID,
            ISNULL(ia.AccountsSeenOnIP, 0) AS AccountsSeenOnIP,
            ISNULL(hr.RecentHWIDCount, 0) AS RecentHWIDCount,
            ISNULL(ir.RecentIPCount, 0) AS RecentIPCount,
            ISNULL(sr.RecentSecurityDetections, 0) AS RecentSecurityDetections,
            c.UsingBot,
            c.UsingMacro,
            CASE WHEN w1.ScopeValue IS NOT NULL OR w2.ScopeValue IS NOT NULL OR w3.ScopeValue IS NOT NULL OR w4.ScopeValue IS NOT NULL THEN 1 ELSE 0 END AS IsWhitelisted,
            CASE WHEN b1.ScopeValue IS NOT NULL OR b2.ScopeValue IS NOT NULL OR b3.ScopeValue IS NOT NULL OR b4.ScopeValue IS NOT NULL THEN 1 ELSE 0 END AS IsBlockedManual,
            COALESCE(b1.Enforcement, b2.Enforcement, b3.Enforcement, b4.Enforcement) AS ManualEnforcement,
            COALESCE(b1.Reason, b2.Reason, b3.Reason, b4.Reason) AS ManualReason
        FROM current_job c
        LEFT JOIN hwid_now hn ON hn.HWID = c.HWID
        LEFT JOIN ip_now inn ON inn.IPAddress = c.IPAddress
        LEFT JOIN subnet_now sn ON sn.Subnet24 = c.Subnet24
        LEFT JOIN hwid_accounts ha ON ha.JID = c.JID
        LEFT JOIN ip_accounts ia ON ia.JID = c.JID
        LEFT JOIN hwid_recent hr ON hr.JID = c.JID
        LEFT JOIN ip_recent ir ON ir.JID = c.JID
        LEFT JOIN security_recent sr ON sr.JID = c.JID
        LEFT JOIN whitelist w1 ON w1.ScopeType = 'JID' AND w1.ScopeValue = CAST(c.JID AS varchar(256))
        LEFT JOIN whitelist w2 ON w2.ScopeType = 'CharID' AND w2.ScopeValue = CAST(c.CharID AS varchar(256))
        LEFT JOIN whitelist w3 ON w3.ScopeType = 'HWID' AND w3.ScopeValue = c.HWID
        LEFT JOIN whitelist w4 ON w4.ScopeType = 'IP' AND w4.ScopeValue = c.IPAddress
        LEFT JOIN blocklist b1 ON b1.ScopeType = 'JID' AND b1.ScopeValue = CAST(c.JID AS varchar(256))
        LEFT JOIN blocklist b2 ON b2.ScopeType = 'CharID' AND b2.ScopeValue = CAST(c.CharID AS varchar(256))
        LEFT JOIN blocklist b3 ON b3.ScopeType = 'HWID' AND b3.ScopeValue = c.HWID
        LEFT JOIN blocklist b4 ON b4.ScopeType = 'IP' AND b4.ScopeValue = c.IPAddress
    )
    INSERT INTO dbo._JobGuardAudit (
        AuditBatchID, CharID, JID, CharName, AccountName, GuildName, JobType, JobTypeName,
        IPAddress, Subnet24, HWID, CurrentJobByHWID, CurrentJobByIP, CurrentJobBySubnet,
        AccountsSeenOnHWID, AccountsSeenOnIP, RecentHWIDCount, RecentIPCount,
        RecentSecurityDetections, UsingBot, UsingMacro, RiskScore, RiskLevel,
        Enforcement, Reasons, CreatedBy
    )
    SELECT
        @AuditBatchID,
        p.CharID,
        p.JID,
        p.CharName,
        p.AccountName,
        p.GuildName,
        p.JobType,
        p.JobTypeName,
        p.IPAddress,
        p.Subnet24,
        p.HWID,
        p.CurrentJobByHWID,
        p.CurrentJobByIP,
        p.CurrentJobBySubnet,
        p.AccountsSeenOnHWID,
        p.AccountsSeenOnIP,
        p.RecentHWIDCount,
        p.RecentIPCount,
        p.RecentSecurityDetections,
        p.UsingBot,
        p.UsingMacro,
        decision.RiskScore,
        decision.RiskLevel,
        decision.Enforcement,
        decision.Reasons,
        @RequestedBy
    FROM prepared p
    CROSS APPLY (
        SELECT
            (CASE WHEN p.CurrentJobByHWID > @MaxAccountsPerHWID THEN 120 WHEN p.CurrentJobByHWID = @MaxAccountsPerHWID THEN 20 ELSE 0 END) +
            (CASE WHEN p.CurrentJobByIP > @MaxAccountsPerIP THEN 80 WHEN p.CurrentJobByIP = @MaxAccountsPerIP THEN 15 ELSE 0 END) +
            (CASE WHEN p.CurrentJobBySubnet > @MaxAccountsPerSubnet THEN 35 ELSE 0 END) +
            (CASE WHEN p.RecentHWIDCount > @MaxRecentHWIDsPerJID THEN 25 ELSE 0 END) +
            (CASE WHEN p.RecentIPCount > @MaxRecentIPsPerJID THEN 20 ELSE 0 END) +
            (CASE WHEN p.AccountsSeenOnHWID > @MaxAccountsPerHWID THEN 30 ELSE 0 END) +
            (CASE WHEN p.AccountsSeenOnIP > (@MaxAccountsPerIP + 2) THEN 15 ELSE 0 END) +
            (CASE WHEN p.UsingBot = 1 THEN 40 ELSE 0 END) +
            (CASE WHEN p.UsingMacro = 1 THEN 20 ELSE 0 END) +
            (CASE WHEN p.RecentSecurityDetections > 0 THEN CASE WHEN p.RecentSecurityDetections * 10 > 30 THEN 30 ELSE p.RecentSecurityDetections * 10 END ELSE 0 END) AS BaseScore,
            CONCAT(
                CASE WHEN p.CurrentJobByHWID > @MaxAccountsPerHWID THEN CONCAT('HWID exacto con ', p.CurrentJobByHWID, ' jobbers | ') WHEN p.CurrentJobByHWID = @MaxAccountsPerHWID THEN CONCAT('HWID exacto en limite (', p.CurrentJobByHWID, ') | ') ELSE '' END,
                CASE WHEN p.CurrentJobByIP > @MaxAccountsPerIP THEN CONCAT('IP exacta con ', p.CurrentJobByIP, ' jobbers | ') WHEN p.CurrentJobByIP = @MaxAccountsPerIP THEN CONCAT('IP exacta en limite (', p.CurrentJobByIP, ') | ') ELSE '' END,
                CASE WHEN p.CurrentJobBySubnet > @MaxAccountsPerSubnet THEN CONCAT('Subnet /24 con ', p.CurrentJobBySubnet, ' jobbers | ') ELSE '' END,
                CASE WHEN p.RecentHWIDCount > @MaxRecentHWIDsPerJID THEN CONCAT('JID con ', p.RecentHWIDCount, ' HWIDs recientes | ') ELSE '' END,
                CASE WHEN p.RecentIPCount > @MaxRecentIPsPerJID THEN CONCAT('JID con ', p.RecentIPCount, ' IPs recientes | ') ELSE '' END,
                CASE WHEN p.AccountsSeenOnHWID > @MaxAccountsPerHWID THEN CONCAT('HWID historico compartido por ', p.AccountsSeenOnHWID, ' cuentas | ') ELSE '' END,
                CASE WHEN p.AccountsSeenOnIP > (@MaxAccountsPerIP + 2) THEN CONCAT('IP historica compartida por ', p.AccountsSeenOnIP, ' cuentas | ') ELSE '' END,
                CASE WHEN p.UsingBot = 1 THEN 'VanGuard UsingBot | ' ELSE '' END,
                CASE WHEN p.UsingMacro = 1 THEN 'VanGuard UsingMacro | ' ELSE '' END,
                CASE WHEN p.RecentSecurityDetections > 0 THEN CONCAT('Detecciones HWID/IP recientes: ', p.RecentSecurityDetections, ' | ') ELSE '' END
            ) AS BaseReasons
    ) calc
    CROSS APPLY (
        SELECT
            CASE
                WHEN p.IsWhitelisted = 1 THEN 0
                WHEN p.IsBlockedManual = 1 THEN @ScoreBlock + 10
                ELSE calc.BaseScore
            END AS RiskScore,
            CASE
                WHEN p.IsWhitelisted = 1 THEN 'LOW'
                WHEN p.IsBlockedManual = 1 OR calc.BaseScore >= @ScoreBlock THEN 'CRITICAL'
                WHEN calc.BaseScore >= @ScoreReview THEN 'HIGH'
                WHEN calc.BaseScore >= @ScoreWatch THEN 'MEDIUM'
                ELSE 'LOW'
            END AS RiskLevel,
            CASE
                WHEN p.IsWhitelisted = 1 THEN 'ALLOW'
                WHEN p.IsBlockedManual = 1 THEN COALESCE(p.ManualEnforcement, 'BLOCK')
                WHEN calc.BaseScore >= @ScoreBlock THEN 'BLOCK'
                WHEN calc.BaseScore >= @ScoreReview THEN 'REVIEW'
                WHEN calc.BaseScore >= @ScoreWatch THEN 'WATCH'
                ELSE 'ALLOW'
            END AS Enforcement,
            CONCAT(
                CASE WHEN p.IsBlockedManual = 1 THEN CONCAT('Manual block: ', COALESCE(p.ManualReason, 'configured'), ' | ') ELSE '' END,
                calc.BaseReasons
            ) AS Reasons
    ) decision
    WHERE p.IsWhitelisted = 0;

    IF @QueueActions = 1
    BEGIN
        INSERT INTO dbo._JobGuardActionQueue (
            AuditBatchID, CharID, JID, CharName, ActionType, ActionParam, Reason, RequestedBy
        )
        SELECT
            a.AuditBatchID,
            a.CharID,
            a.JID,
            a.CharName,
            CASE WHEN a.Enforcement = 'BLOCK' THEN @BlockActionType ELSE @ReviewActionType END,
            CASE WHEN (a.Enforcement IN ('BLOCK', 'REVIEW')) AND (CASE WHEN a.Enforcement = 'BLOCK' THEN @BlockActionType ELSE @ReviewActionType END) = 'BAN_ACTION' THEN 1 ELSE NULL END,
            a.Reasons,
            @RequestedBy
        FROM dbo._JobGuardAudit a
        WHERE a.AuditBatchID = @AuditBatchID
          AND (
                (a.Enforcement = 'BLOCK' AND @QueueBlockActions = 1 AND @BlockActionType <> 'NONE')
             OR (a.Enforcement = 'REVIEW' AND @QueueReviewActions = 1 AND @ReviewActionType <> 'NONE')
          )
          AND NOT EXISTS (
                SELECT 1
                FROM dbo._JobGuardActionQueue q
                WHERE q.Status = 'PENDING'
                  AND q.JID = a.JID
                  AND q.CharID = a.CharID
                  AND q.ActionType = CASE WHEN a.Enforcement = 'BLOCK' THEN @BlockActionType ELSE @ReviewActionType END
          );
    END;

    IF @ExecuteQueuedActions = 1
        EXEC dbo._JobGuard_ProcessActionQueue @RequestedBy = @RequestedBy;

    SELECT @AuditBatchID AS AuditBatchID;

    SELECT Enforcement, COUNT(*) AS Total
    FROM dbo._JobGuardAudit
    WHERE AuditBatchID = @AuditBatchID
    GROUP BY Enforcement
    ORDER BY Total DESC;

    SELECT TOP 50
        CharName, AccountName, GuildName, JobTypeName, IPAddress, HWID,
        RiskScore, RiskLevel, Enforcement, Reasons
    FROM dbo._JobGuardAudit
    WHERE AuditBatchID = @AuditBatchID
    ORDER BY RiskScore DESC, CharName ASC;
END;
GO

/*
Modo de uso recomendado:

1. Revisar configuracion:
   SELECT * FROM dbo._JobGuardConfig;

2. Ejecutar un ciclo manual:
   EXEC dbo._JobGuard_Evaluate @RequestedBy = 'Hachu', @QueueActions = 1;

3. Procesar acciones pendientes:
   EXEC dbo._JobGuard_ProcessActionQueue @RequestedBy = 'Hachu';

4. Ver dashboard:
   EXEC dbo._JobGuard_Dashboard;

5. Agregar excepciones:
   INSERT INTO dbo._JobGuardWhitelist (ScopeType, ScopeValue, Reason, CreatedBy)
   VALUES ('JID', '123', N'Jugador autorizado', 'Hachu');

6. Bloqueo manual:
   INSERT INTO dbo._JobGuardBlockList (ScopeType, ScopeValue, Enforcement, Reason, CreatedBy)
   VALUES ('HWID', 'ABCDEF...', 'BLOCK', N'HWID evasor detectado', 'Hachu');

Sugerencia operativa:
- Programa dbo._JobGuard_Evaluate cada 30 a 60 segundos con SQL Server Agent.
- Deja ExecuteQueuedActions = 0 al inicio para validar analiticas sin expulsar jugadores.
- Cuando verifiques los hallazgos, activa QueueBlockActions y luego ExecuteQueuedActions.
*/
