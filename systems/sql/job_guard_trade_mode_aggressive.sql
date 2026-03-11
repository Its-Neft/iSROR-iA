USE [SILKROAD_R_SYSTEMS];
GO

IF OBJECT_ID('dbo._JobGuard_CheckRealtimeViolation', 'P') IS NULL
    THROW 50011, 'Install job_guard_trade_realtime_core.sql before this script.', 1;
GO

;WITH cfg AS (
    SELECT TOP 1 *
    FROM dbo._JobGuardConfig
    WHERE IsEnabled = 1
    ORDER BY UpdatedAt DESC, ConfigID DESC
)
UPDATE cfg
SET
    RealtimeMode = 'AGGRESSIVE',
    RealtimeDenyAt = 'REVIEW',
    PreventJobSuitEquip = 1,
    PreventJobRegister = 1,
    SendPlayerNotice = 1,
    SendPlayerMessageBox = 1,
    PlayerNoticeType = 1,
    PlayerMessageBoxID = 90101,
    PlayerMessageBoxTimeoutMs = 6000,
    PlayerMessageBoxTitle = 'UIIT_STT_CONFIRM_BOX',
    PlayerDenyNoticeTemplate = 'Job blocked by Job Guard. Suspicious multi-job activity was detected.',
    PlayerDenyBoxTemplate = 'Job Guard blocked this action because the server detected suspicious multi-job behavior on your HWID or IP.',
    DiscordEnabled = 1,
    QueueDiscordOnWatch = 0,
    QueueDiscordOnReview = 1,
    QueueDiscordOnBlock = 1,
    ForceLeaveOnEquipViolation = 1,
    ForceDisconnectOnEquipViolation = 1,
    QueueReviewActions = 0,
    QueueBlockActions = 1,
    ExecuteQueuedActions = 1,
    ReviewActionType = 'NONE',
    BlockActionType = 'DISCONNECT_JID',
    UpdatedAt = GETDATE(),
    Notes = LEFT(COALESCE(Notes + N' | ', N'') + N'Aggressive realtime mode enabled.', 500);
GO

USE [VanGuard];
GO

IF OBJECT_ID('dbo._GameServerControlJobSuit', 'P') IS NOT NULL
    DROP PROCEDURE dbo._GameServerControlJobSuit;
GO

CREATE PROCEDURE [dbo].[_GameServerControlJobSuit]
    @CharID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @IsAllowed bit = 1,
        @RiskScore int = 0,
        @RiskLevel varchar(16) = 'LOW',
        @Enforcement varchar(32) = 'ALLOW',
        @Reasons nvarchar(1000) = NULL,
        @PlayerNotice varchar(512) = NULL,
        @PlayerBoxTitle varchar(255) = NULL,
        @PlayerBoxDescription varchar(1024) = NULL,
        @AuditID bigint = NULL,
        @SendPlayerNotice bit = 1,
        @SendPlayerMessageBox bit = 1,
        @PlayerNoticeType tinyint = 1,
        @PlayerMessageBoxID int = 90101,
        @PlayerMessageBoxTimeoutMs int = 6000;

    EXEC [SILKROAD_R_SYSTEMS].dbo._JobGuard_CheckRealtimeViolation
        @CharID = @CharID,
        @EventType = 'JOB_SUIT_ATTEMPT',
        @RequestedBy = 'HOOK_JOB_SUIT',
        @IsAllowed = @IsAllowed OUTPUT,
        @RiskScore = @RiskScore OUTPUT,
        @RiskLevel = @RiskLevel OUTPUT,
        @Enforcement = @Enforcement OUTPUT,
        @Reasons = @Reasons OUTPUT,
        @PlayerNotice = @PlayerNotice OUTPUT,
        @PlayerBoxTitle = @PlayerBoxTitle OUTPUT,
        @PlayerBoxDescription = @PlayerBoxDescription OUTPUT,
        @AuditID = @AuditID OUTPUT;

    SELECT TOP 1
        @SendPlayerNotice = SendPlayerNotice,
        @SendPlayerMessageBox = SendPlayerMessageBox,
        @PlayerNoticeType = PlayerNoticeType,
        @PlayerMessageBoxID = PlayerMessageBoxID,
        @PlayerMessageBoxTimeoutMs = PlayerMessageBoxTimeoutMs
    FROM [SILKROAD_R_SYSTEMS].dbo._JobGuardConfig
    WHERE IsEnabled = 1
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    IF @IsAllowed = 0
    BEGIN
        IF @SendPlayerNotice = 1 AND @PlayerNotice IS NOT NULL
            EXEC dbo._ShardManagerSendNotice @CharID, @PlayerNoticeType, @PlayerNotice;

        IF @SendPlayerMessageBox = 1 AND @PlayerBoxTitle IS NOT NULL AND @PlayerBoxDescription IS NOT NULL
            EXEC dbo._ShardManagerMessageBox_Show @CharID, @PlayerMessageBoxID, @PlayerMessageBoxTimeoutMs, @PlayerBoxTitle, @PlayerBoxDescription;

        RETURN 0;
    END;

    RETURN 1;
END;
GO

IF OBJECT_ID('dbo._GameServerOnEquipJobSuccess', 'P') IS NOT NULL
    DROP PROCEDURE dbo._GameServerOnEquipJobSuccess;
GO

CREATE PROCEDURE [dbo].[_GameServerOnEquipJobSuccess]
    @CharID INT,
    @JobType TINYINT,
    @Equipping TINYINT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Equipping <> 1
        RETURN;

    DECLARE
        @IsAllowed bit = 1,
        @RiskScore int = 0,
        @RiskLevel varchar(16) = 'LOW',
        @Enforcement varchar(32) = 'ALLOW',
        @Reasons nvarchar(1000) = NULL,
        @PlayerNotice varchar(512) = NULL,
        @PlayerBoxTitle varchar(255) = NULL,
        @PlayerBoxDescription varchar(1024) = NULL,
        @AuditID bigint = NULL,
        @SendPlayerNotice bit = 1,
        @SendPlayerMessageBox bit = 1,
        @PlayerNoticeType tinyint = 1,
        @PlayerMessageBoxID int = 90101,
        @PlayerMessageBoxTimeoutMs int = 6000,
        @ForceLeave bit = 0,
        @ForceDisconnect bit = 0,
        @JID int = NULL;

    EXEC [SILKROAD_R_SYSTEMS].dbo._JobGuard_CheckRealtimeViolation
        @CharID = @CharID,
        @JobType = @JobType,
        @EventType = 'JOB_EQUIP_POSTCHECK',
        @RequestedBy = 'HOOK_EQUIP_POSTCHECK',
        @IsAllowed = @IsAllowed OUTPUT,
        @RiskScore = @RiskScore OUTPUT,
        @RiskLevel = @RiskLevel OUTPUT,
        @Enforcement = @Enforcement OUTPUT,
        @Reasons = @Reasons OUTPUT,
        @PlayerNotice = @PlayerNotice OUTPUT,
        @PlayerBoxTitle = @PlayerBoxTitle OUTPUT,
        @PlayerBoxDescription = @PlayerBoxDescription OUTPUT,
        @AuditID = @AuditID OUTPUT;

    IF @IsAllowed = 1
        RETURN;

    SELECT TOP 1
        @SendPlayerNotice = SendPlayerNotice,
        @SendPlayerMessageBox = SendPlayerMessageBox,
        @PlayerNoticeType = PlayerNoticeType,
        @PlayerMessageBoxID = PlayerMessageBoxID,
        @PlayerMessageBoxTimeoutMs = PlayerMessageBoxTimeoutMs,
        @ForceLeave = ForceLeaveOnEquipViolation,
        @ForceDisconnect = ForceDisconnectOnEquipViolation
    FROM [SILKROAD_R_SYSTEMS].dbo._JobGuardConfig
    WHERE IsEnabled = 1
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    IF @ForceLeave = 1
        SET @PlayerNotice = LEFT(COALESCE(@PlayerNotice, 'Job Guard violation detected.') + ' You were removed from job.', 512);

    IF @ForceDisconnect = 1
        SET @PlayerBoxDescription = LEFT(COALESCE(@PlayerBoxDescription, 'Job Guard violation detected.') + ' The account will be disconnected.', 1024);

    IF @SendPlayerNotice = 1
        EXEC dbo._ShardManagerSendNotice @CharID, @PlayerNoticeType, LEFT(COALESCE(@PlayerNotice, 'Job Guard violation detected after equip.'), 512);

    IF @SendPlayerMessageBox = 1
        EXEC dbo._ShardManagerMessageBox_Show @CharID, @PlayerMessageBoxID, @PlayerMessageBoxTimeoutMs, COALESCE(@PlayerBoxTitle, 'UIIT_STT_CONFIRM_BOX'), COALESCE(@PlayerBoxDescription, 'Job Guard violation detected after equip.');

    IF @ForceLeave = 1
        EXEC [SILKROAD_R_SHARD].dbo._ShardManagerOnLeaveJob @CharID = @CharID;

    IF @ForceDisconnect = 1
    BEGIN
        SELECT TOP 1 @JID = JID
        FROM dbo._GameServerOnlinePlayerStatus WITH (NOLOCK)
        WHERE CharID = @CharID;

        IF @JID IS NOT NULL
            EXEC dbo._ShardManagerDisconnectPlayerByJID @JID = @JID;
    END;
END;
GO

USE [SILKROAD_R_SHARD];
GO

IF OBJECT_ID('dbo._ShardManagerControlJobRegister', 'P') IS NOT NULL
    DROP PROCEDURE dbo._ShardManagerControlJobRegister;
GO

CREATE PROCEDURE [dbo].[_ShardManagerControlJobRegister]
    @JID INT,
    @CharName VARCHAR(32),
    @JobType TINYINT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @CharID int,
        @IsAllowed bit = 1,
        @RiskScore int = 0,
        @RiskLevel varchar(16) = 'LOW',
        @Enforcement varchar(32) = 'ALLOW',
        @Reasons nvarchar(1000) = NULL,
        @PlayerNotice varchar(512) = NULL,
        @PlayerBoxTitle varchar(255) = NULL,
        @PlayerBoxDescription varchar(1024) = NULL,
        @AuditID bigint = NULL,
        @SendPlayerNotice bit = 1,
        @SendPlayerMessageBox bit = 1,
        @PlayerNoticeType tinyint = 1,
        @PlayerMessageBoxID int = 90101,
        @PlayerMessageBoxTimeoutMs int = 6000;

    SELECT TOP 1 @CharID = CharID
    FROM dbo._Char WITH (NOLOCK)
    WHERE CharName16 = @CharName;

    IF @CharID IS NULL
    BEGIN
        SELECT 1;
        RETURN;
    END;

    EXEC [SILKROAD_R_SYSTEMS].dbo._JobGuard_CheckRealtimeViolation
        @CharID = @CharID,
        @JID = @JID,
        @CharName = @CharName,
        @JobType = @JobType,
        @EventType = 'JOB_REGISTER_ATTEMPT',
        @RequestedBy = 'HOOK_JOB_REGISTER',
        @IsAllowed = @IsAllowed OUTPUT,
        @RiskScore = @RiskScore OUTPUT,
        @RiskLevel = @RiskLevel OUTPUT,
        @Enforcement = @Enforcement OUTPUT,
        @Reasons = @Reasons OUTPUT,
        @PlayerNotice = @PlayerNotice OUTPUT,
        @PlayerBoxTitle = @PlayerBoxTitle OUTPUT,
        @PlayerBoxDescription = @PlayerBoxDescription OUTPUT,
        @AuditID = @AuditID OUTPUT;

    SELECT TOP 1
        @SendPlayerNotice = SendPlayerNotice,
        @SendPlayerMessageBox = SendPlayerMessageBox,
        @PlayerNoticeType = PlayerNoticeType,
        @PlayerMessageBoxID = PlayerMessageBoxID,
        @PlayerMessageBoxTimeoutMs = PlayerMessageBoxTimeoutMs
    FROM [SILKROAD_R_SYSTEMS].dbo._JobGuardConfig
    WHERE IsEnabled = 1
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    IF @IsAllowed = 0
    BEGIN
        IF @SendPlayerNotice = 1 AND @PlayerNotice IS NOT NULL
            EXEC [VanGuard].dbo._ShardManagerSendNotice @CharID, @PlayerNoticeType, @PlayerNotice;

        IF @SendPlayerMessageBox = 1 AND @PlayerBoxTitle IS NOT NULL AND @PlayerBoxDescription IS NOT NULL
            EXEC [VanGuard].dbo._ShardManagerMessageBox_Show @CharID, @PlayerMessageBoxID, @PlayerMessageBoxTimeoutMs, @PlayerBoxTitle, @PlayerBoxDescription;

        SELECT 0;
        RETURN;
    END;

    SELECT 1;
END;
GO

/*
Aggressive mode:
- Blocks suit equip and job register on REVIEW and BLOCK decisions.
- Sends in-game notice and message box.
- Queues Discord alerts for REVIEW and BLOCK.
- If a player bypasses the pre-check and equips anyway, the script can remove the player from job and disconnect the account.
- Keeps periodic block actions enabled for current violators.
*/
