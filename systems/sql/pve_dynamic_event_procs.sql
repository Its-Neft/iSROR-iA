USE [SILKROAD_R_SYSTEMS];
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('dbo._PveDyn_DiscordQueue_Dequeue', 'P') IS NOT NULL
    DROP PROCEDURE dbo._PveDyn_DiscordQueue_Dequeue;
GO

CREATE PROCEDURE dbo._PveDyn_DiscordQueue_Dequeue
    @Take int = 10
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH next_items AS (
        SELECT TOP (@Take) QueueID
        FROM dbo._PveDynDiscordQueue WITH (ROWLOCK, READPAST, UPDLOCK)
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
        inserted.EventID,
        inserted.QueueType,
        inserted.Severity,
        inserted.Title,
        inserted.Message,
        inserted.AttemptCount,
        inserted.CreatedAt
    FROM dbo._PveDynDiscordQueue q
    JOIN next_items n
        ON n.QueueID = q.QueueID;
END;
GO

IF OBJECT_ID('dbo._PveDyn_DiscordQueue_MarkDone', 'P') IS NOT NULL
    DROP PROCEDURE dbo._PveDyn_DiscordQueue_MarkDone;
GO

CREATE PROCEDURE dbo._PveDyn_DiscordQueue_MarkDone
    @QueueID bigint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo._PveDynDiscordQueue
    SET
        Status = 'DONE',
        ProcessedAt = GETDATE(),
        LastError = NULL
    WHERE QueueID = @QueueID;
END;
GO

IF OBJECT_ID('dbo._PveDyn_DiscordQueue_MarkFailed', 'P') IS NOT NULL
    DROP PROCEDURE dbo._PveDyn_DiscordQueue_MarkFailed;
GO

CREATE PROCEDURE dbo._PveDyn_DiscordQueue_MarkFailed
    @QueueID bigint,
    @ErrorMessage nvarchar(1000)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo._PveDynDiscordQueue
    SET
        Status = CASE WHEN AttemptCount >= 5 THEN 'FAILED' ELSE 'PENDING' END,
        ProcessedAt = CASE WHEN AttemptCount >= 5 THEN GETDATE() ELSE NULL END,
        LastError = LEFT(@ErrorMessage, 1000)
    WHERE QueueID = @QueueID;
END;
GO

IF OBJECT_ID('dbo._PveDyn_QueueDiscord', 'P') IS NOT NULL
    DROP PROCEDURE dbo._PveDyn_QueueDiscord;
GO

CREATE PROCEDURE dbo._PveDyn_QueueDiscord
    @EventID uniqueidentifier = NULL,
    @QueueType varchar(32),
    @Severity varchar(16),
    @Title varchar(128),
    @Message nvarchar(1000)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo._PveDynDiscordQueue (
        EventID,
        QueueType,
        Severity,
        Title,
        Message
    )
    VALUES (
        @EventID,
        @QueueType,
        @Severity,
        LEFT(@Title, 128),
        LEFT(@Message, 1000)
    );
END;
GO

IF OBJECT_ID('dbo._PveDyn_CaptureActivitySnapshot', 'P') IS NOT NULL
    DROP PROCEDURE dbo._PveDyn_CaptureActivitySnapshot;
GO

CREATE PROCEDURE dbo._PveDyn_CaptureActivitySnapshot
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @OnlinePlayers int = 0,
        @SafeZonePlayers int = 0,
        @JobPlayers int = 0,
        @TopRegionID int = NULL,
        @TopRegionPlayers int = NULL;

    SELECT
        @OnlinePlayers = COUNT(*),
        @SafeZonePlayers = SUM(CASE WHEN IsInSafeZone = 1 THEN 1 ELSE 0 END),
        @JobPlayers = SUM(CASE WHEN IsInJobMode = 1 THEN 1 ELSE 0 END)
    FROM [VanGuard].dbo._GameServerOnlinePlayerStatus WITH (NOLOCK)
    WHERE Status = 1;

    SELECT TOP 1
        @TopRegionID = Region,
        @TopRegionPlayers = COUNT(*)
    FROM [VanGuard].dbo._GameServerOnlinePlayerStatus WITH (NOLOCK)
    WHERE Status = 1
    GROUP BY Region
    ORDER BY COUNT(*) DESC, Region ASC;

    INSERT INTO dbo._PveDynActivitySnapshot (
        OnlinePlayers,
        SafeZonePlayers,
        JobPlayers,
        TopRegionID,
        TopRegionPlayers
    )
    VALUES (
        ISNULL(@OnlinePlayers, 0),
        ISNULL(@SafeZonePlayers, 0),
        ISNULL(@JobPlayers, 0),
        @TopRegionID,
        @TopRegionPlayers
    );

    SELECT TOP 1 *
    FROM dbo._PveDynActivitySnapshot
    ORDER BY SnapshotID DESC;
END;
GO

IF OBJECT_ID('dbo._PveDyn_RescheduleNextRoll', 'P') IS NOT NULL
    DROP PROCEDURE dbo._PveDyn_RescheduleNextRoll;
GO

CREATE PROCEDURE dbo._PveDyn_RescheduleNextRoll
    @OnlinePlayers int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @LowOnlineMax int,
        @MediumOnlineMax int,
        @LowMin int,
        @LowMax int,
        @MediumMin int,
        @MediumMax int,
        @HighMin int,
        @HighMax int,
        @DelayMin int,
        @DelayMax int,
        @RandomOffset int,
        @Band varchar(16);

    IF @OnlinePlayers IS NULL
        SELECT TOP 1 @OnlinePlayers = OnlinePlayers
        FROM dbo._PveDynActivitySnapshot
        ORDER BY SnapshotID DESC;

    SELECT TOP 1
        @LowOnlineMax = LowOnlineMax,
        @MediumOnlineMax = MediumOnlineMax,
        @LowMin = LowIntervalMinMinutes,
        @LowMax = LowIntervalMaxMinutes,
        @MediumMin = MediumIntervalMinMinutes,
        @MediumMax = MediumIntervalMaxMinutes,
        @HighMin = HighIntervalMinMinutes,
        @HighMax = HighIntervalMaxMinutes
    FROM dbo._PveDynConfig
    WHERE IsEnabled = 1
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    SET @Band = CASE
        WHEN ISNULL(@OnlinePlayers, 0) <= ISNULL(@LowOnlineMax, 40) THEN 'LOW'
        WHEN ISNULL(@OnlinePlayers, 0) <= ISNULL(@MediumOnlineMax, 100) THEN 'MEDIUM'
        ELSE 'HIGH'
    END;

    SET @DelayMin = CASE @Band
        WHEN 'LOW' THEN @LowMin
        WHEN 'MEDIUM' THEN @MediumMin
        ELSE @HighMin
    END;

    SET @DelayMax = CASE @Band
        WHEN 'LOW' THEN @LowMax
        WHEN 'MEDIUM' THEN @MediumMax
        ELSE @HighMax
    END;

    IF @DelayMax < @DelayMin
        SET @DelayMax = @DelayMin;

    SET @RandomOffset = ABS(CHECKSUM(NEWID())) % ((@DelayMax - @DelayMin) + 1);

    UPDATE dbo._PveDynConfig
    SET
        NextEventRollAt = DATEADD(minute, @DelayMin + @RandomOffset, GETDATE()),
        UpdatedAt = GETDATE()
    WHERE ConfigID = (
        SELECT TOP 1 ConfigID
        FROM dbo._PveDynConfig
        WHERE IsEnabled = 1
        ORDER BY UpdatedAt DESC, ConfigID DESC
    );

    SELECT TOP 1 NextEventRollAt
    FROM dbo._PveDynConfig
    WHERE IsEnabled = 1
    ORDER BY UpdatedAt DESC, ConfigID DESC;
END;
GO

IF OBJECT_ID('dbo._PveDyn_FinishEvent', 'P') IS NOT NULL
    DROP PROCEDURE dbo._PveDyn_FinishEvent;
GO

CREATE PROCEDURE dbo._PveDyn_FinishEvent
    @EventID uniqueidentifier,
    @Result varchar(16),
    @WinnerCharID int = NULL,
    @WinnerCharName varchar(64) = NULL,
    @RequestedBy varchar(64) = 'SQL'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @EventName varchar(128),
        @EventKeyPrefix varchar(128),
        @SpawnCount int,
        @QueueDiscordOnFinish bit = 1,
        @NoticeType tinyint = 3,
        @SpawnIndex int = 1,
        @SpawnKey varchar(128),
        @Message varchar(512);

    SELECT TOP 1
        @EventName = EventName,
        @EventKeyPrefix = EventKeyPrefix,
        @SpawnCount = SpawnCount
    FROM dbo._PveDynActiveEvent
    WHERE EventID = @EventID;

    IF @EventName IS NULL
        RETURN;

    SELECT TOP 1
        @QueueDiscordOnFinish = QueueDiscordOnFinish,
        @NoticeType = NoticeType
    FROM dbo._PveDynConfig
    WHERE IsEnabled = 1
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    UPDATE dbo._PveDynActiveEvent
    SET
        Status = CASE WHEN @Result = 'SUCCESS' THEN 'FINISHED' ELSE 'FAILED' END,
        FinishedAt = GETDATE(),
        WinnerCharID = @WinnerCharID,
        WinnerCharName = @WinnerCharName,
        Notes = LEFT(COALESCE(Notes + N' | ', N'') + N'Finished by ' + @RequestedBy, 1000)
    WHERE EventID = @EventID;

    WHILE @SpawnIndex <= ISNULL(@SpawnCount, 0)
    BEGIN
        SET @SpawnKey = CONCAT(@EventKeyPrefix, '_', @SpawnIndex);
        EXEC [VanGuard].dbo._ShardManagerSpawnObjectRemoveByKey @Key = @SpawnKey;
        SET @SpawnIndex = @SpawnIndex + 1;
    END;

    UPDATE dbo._PveDynAttackLock
    SET
        IsActive = 0,
        LastSeenAt = GETDATE()
    WHERE EventID = @EventID;

    SET @Message = CASE
        WHEN @Result = 'SUCCESS' AND @WinnerCharName IS NOT NULL THEN CONCAT('[PVE] ', @EventName, ' ended. Winner: ', @WinnerCharName, '.')
        WHEN @Result = 'SUCCESS' THEN CONCAT('[PVE] ', @EventName, ' ended successfully.')
        ELSE CONCAT('[PVE] ', @EventName, ' ended with no winner.')
    END;

    EXEC [VanGuard].dbo._ShardManagerSendNotice 0, @NoticeType, @Message;

    INSERT INTO dbo._PveDynEventLog (EventID, LogType, Severity, CharID, CharName, Details)
    VALUES (
        @EventID,
        'EVENT_FINISH',
        CASE WHEN @Result = 'SUCCESS' THEN 'INFO' ELSE 'WARN' END,
        @WinnerCharID,
        @WinnerCharName,
        @Message
    );

    IF @QueueDiscordOnFinish = 1
        EXEC dbo._PveDyn_QueueDiscord
            @EventID = @EventID,
            @QueueType = 'EVENT_FINISH',
            @Severity = CASE WHEN @Result = 'SUCCESS' THEN 'INFO' ELSE 'WARN' END,
            @Title = @EventName,
            @Message = @Message;

    UPDATE dbo._PveDynConfig
    SET
        LastEventFinishedAt = GETDATE(),
        UpdatedAt = GETDATE()
    WHERE ConfigID = (
        SELECT TOP 1 ConfigID
        FROM dbo._PveDynConfig
        WHERE IsEnabled = 1
        ORDER BY UpdatedAt DESC, ConfigID DESC
    );

    DECLARE @OnlinePlayers int = NULL;
    SELECT TOP 1 @OnlinePlayers = OnlinePlayers
    FROM dbo._PveDynActivitySnapshot
    ORDER BY SnapshotID DESC;

    EXEC dbo._PveDyn_RescheduleNextRoll @OnlinePlayers = @OnlinePlayers;
END;
GO

IF OBJECT_ID('dbo._PveDyn_StartEvent', 'P') IS NOT NULL
    DROP PROCEDURE dbo._PveDyn_StartEvent;
GO

CREATE PROCEDURE dbo._PveDyn_StartEvent
    @RequestedBy varchar(64) = 'SQL'
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM dbo._PveDynActiveEvent
        WHERE Status IN ('SPAWNED', 'ACTIVE')
    )
        RETURN;

    DECLARE
        @OnlinePlayers int = 0,
        @TopRegionID int = NULL,
        @LowOnlineMax int,
        @MediumOnlineMax int,
        @MaxEventDurationMinutes int,
        @NoticeType tinyint,
        @QueueDiscordOnStart bit,
        @Band varchar(16),
        @BossPoolID int,
        @SpawnPointID int,
        @RefObjID int,
        @MonsterCodeName varchar(128),
        @DisplayName varchar(128),
        @MonsterKind varchar(16),
        @SpawnObjectType int,
        @SpawnCount int,
        @KillTarget int,
        @WorldID smallint,
        @WorldLayerID smallint,
        @SpawnRadius float,
        @RegionID smallint,
        @PosX float,
        @PosY float,
        @PosZ float,
        @EventID uniqueidentifier = NEWID(),
        @EventKeyPrefix varchar(128),
        @EventName varchar(128),
        @SpawnIndex int = 1,
        @SpawnKey varchar(128),
        @Message varchar(512),
        @OffsetX float,
        @OffsetY float;

    SELECT TOP 1
        @OnlinePlayers = OnlinePlayers,
        @TopRegionID = TopRegionID
    FROM dbo._PveDynActivitySnapshot
    ORDER BY SnapshotID DESC;

    SELECT TOP 1
        @LowOnlineMax = LowOnlineMax,
        @MediumOnlineMax = MediumOnlineMax,
        @MaxEventDurationMinutes = MaxEventDurationMinutes,
        @NoticeType = NoticeType,
        @QueueDiscordOnStart = QueueDiscordOnStart
    FROM dbo._PveDynConfig
    WHERE IsEnabled = 1
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    SET @Band = CASE
        WHEN ISNULL(@OnlinePlayers, 0) <= ISNULL(@LowOnlineMax, 40) THEN 'LOW'
        WHEN ISNULL(@OnlinePlayers, 0) <= ISNULL(@MediumOnlineMax, 100) THEN 'MEDIUM'
        ELSE 'HIGH'
    END;

    SELECT TOP 1
        @BossPoolID = BossPoolID,
        @RefObjID = RefObjID,
        @MonsterCodeName = MonsterCodeName,
        @DisplayName = DisplayName,
        @MonsterKind = MonsterKind,
        @SpawnObjectType = SpawnObjectType,
        @SpawnCount = SpawnCount,
        @KillTarget = KillTarget,
        @WorldID = WorldID,
        @WorldLayerID = WorldLayerID,
        @SpawnRadius = SpawnRadius
    FROM dbo._PveDynBossPool
    WHERE IsEnabled = 1
      AND MinOnlinePlayers <= ISNULL(@OnlinePlayers, 0)
      AND (ActivityBand = 'ANY' OR ActivityBand = @Band)
    ORDER BY
        CASE WHEN ActivityBand = @Band THEN 0 ELSE 1 END,
        (ABS(CHECKSUM(NEWID())) % 10000) * Weight DESC;

    IF @BossPoolID IS NULL
        RETURN;

    SELECT TOP 1
        @SpawnPointID = SpawnPointID,
        @RegionID = RegionID,
        @PosX = PosX,
        @PosY = PosY,
        @PosZ = PosZ,
        @WorldID = WorldID,
        @WorldLayerID = WorldLayerID
    FROM dbo._PveDynSpawnPoint
    WHERE IsEnabled = 1
      AND MinPlayers <= ISNULL(@OnlinePlayers, 0)
      AND (ActivityBand = 'ANY' OR ActivityBand = @Band)
    ORDER BY
        CASE WHEN RegionID = ISNULL(@TopRegionID, -1) THEN 0 ELSE 1 END,
        (ABS(CHECKSUM(NEWID())) % 10000) * Weight DESC;

    IF @SpawnPointID IS NULL
        RETURN;

    SET @EventName = CONCAT(@DisplayName, ' ', @Band, ' PVE');
    SET @EventKeyPrefix = CONCAT('PVEAUTO_', CONVERT(varchar(36), @EventID));

    INSERT INTO dbo._PveDynActiveEvent (
        EventID,
        BossPoolID,
        SpawnPointID,
        Status,
        EventName,
        MonsterKind,
        RefObjID,
        MonsterCodeName,
        EventKeyPrefix,
        StartedAt,
        ExpiresAt,
        WorldID,
        WorldLayerID,
        RegionID,
        PosX,
        PosY,
        PosZ,
        SpawnCount,
        KillTarget,
        TriggerBand,
        TriggerOnlinePlayers,
        TriggerTopRegionID,
        Notes
    )
    VALUES (
        @EventID,
        @BossPoolID,
        @SpawnPointID,
        'SPAWNED',
        @EventName,
        @MonsterKind,
        @RefObjID,
        @MonsterCodeName,
        @EventKeyPrefix,
        GETDATE(),
        DATEADD(minute, @MaxEventDurationMinutes, GETDATE()),
        @WorldID,
        @WorldLayerID,
        @RegionID,
        @PosX,
        @PosY,
        @PosZ,
        @SpawnCount,
        @KillTarget,
        @Band,
        ISNULL(@OnlinePlayers, 0),
        @TopRegionID,
        CONCAT('Started by ', @RequestedBy)
    );

    WHILE @SpawnIndex <= @SpawnCount
    BEGIN
        SET @SpawnKey = CONCAT(@EventKeyPrefix, '_', @SpawnIndex);
        SET @OffsetX = ((ABS(CHECKSUM(NEWID())) % 2001) - 1000) / 1000.0 * @SpawnRadius;
        SET @OffsetY = ((ABS(CHECKSUM(NEWID())) % 2001) - 1000) / 1000.0 * @SpawnRadius;

        EXEC [VanGuard].dbo._ShardManagerSpawnObjectByKey
            @Key = @SpawnKey,
            @ObjID = @RefObjID,
            @RegionID = @RegionID,
            @X = @PosX + @OffsetX,
            @Y = @PosY,
            @Z = @PosZ + @OffsetY,
            @WorldID = @WorldID,
            @WorldLayerID = @WorldLayerID,
            @Range = @SpawnRadius,
            @Type = @SpawnObjectType;

        SET @SpawnIndex = @SpawnIndex + 1;
    END;

    UPDATE dbo._PveDynConfig
    SET
        LastEventStartedAt = GETDATE(),
        NextEventRollAt = NULL,
        UpdatedAt = GETDATE()
    WHERE ConfigID = (
        SELECT TOP 1 ConfigID
        FROM dbo._PveDynConfig
        WHERE IsEnabled = 1
        ORDER BY UpdatedAt DESC, ConfigID DESC
    );

    SET @Message = CONCAT('[PVE] ', @EventName, ' started near region ', @RegionID, '. Monster: ', @DisplayName, '.');
    EXEC [VanGuard].dbo._ShardManagerSendNotice 0, @NoticeType, @Message;

    INSERT INTO dbo._PveDynEventLog (EventID, LogType, Severity, Details)
    VALUES (@EventID, 'EVENT_START', 'INFO', @Message);

    IF @QueueDiscordOnStart = 1
        EXEC dbo._PveDyn_QueueDiscord
            @EventID = @EventID,
            @QueueType = 'EVENT_START',
            @Severity = 'INFO',
            @Title = @EventName,
            @Message = @Message;
END;
GO

IF OBJECT_ID('dbo._PveDyn_ControlMonsterAttack', 'P') IS NOT NULL
    DROP PROCEDURE dbo._PveDyn_ControlMonsterAttack;
GO

CREATE PROCEDURE dbo._PveDyn_ControlMonsterAttack
    @CharID int,
    @MonsterRefObjID int,
    @Allow bit OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @EventID uniqueidentifier,
        @QueueDiscordOnDeny bit,
        @NoticeType tinyint,
        @HWID varchar(256),
        @JID int,
        @CharName varchar(64),
        @CurrentPrimaryCharID int,
        @CurrentPrimaryStatus int,
        @Message varchar(512);

    SET @Allow = 1;

    SELECT TOP 1
        @EventID = EventID
    FROM dbo._PveDynActiveEvent
    WHERE Status IN ('SPAWNED', 'ACTIVE')
      AND RefObjID = @MonsterRefObjID
    ORDER BY StartedAt DESC;

    IF @EventID IS NULL
        RETURN;

    SELECT TOP 1
        @QueueDiscordOnDeny = QueueDiscordOnDeny,
        @NoticeType = NoticeType
    FROM dbo._PveDynConfig
    WHERE IsEnabled = 1
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    SELECT TOP 1
        @HWID = CAST(HWID AS varchar(256)),
        @JID = JID,
        @CharName = CharName
    FROM [VanGuard].dbo._GameServerOnlinePlayerStatus WITH (NOLOCK)
    WHERE CharID = @CharID;

    IF @HWID IS NULL
        RETURN;

    SELECT TOP 1
        @CurrentPrimaryCharID = PrimaryCharID
    FROM dbo._PveDynAttackLock
    WHERE EventID = @EventID
      AND HWID = @HWID
      AND IsActive = 1
    ORDER BY LastSeenAt DESC, LockID DESC;

    IF @CurrentPrimaryCharID IS NULL
    BEGIN
        INSERT INTO dbo._PveDynAttackLock (
            EventID,
            HWID,
            PrimaryCharID,
            PrimaryJID
        )
        VALUES (
            @EventID,
            @HWID,
            @CharID,
            @JID
        );

        RETURN;
    END;

    IF @CurrentPrimaryCharID = @CharID
    BEGIN
        UPDATE dbo._PveDynAttackLock
        SET LastSeenAt = GETDATE()
        WHERE EventID = @EventID
          AND HWID = @HWID
          AND IsActive = 1;

        RETURN;
    END;

    SELECT TOP 1 @CurrentPrimaryStatus = Status
    FROM [VanGuard].dbo._GameServerOnlinePlayerStatus WITH (NOLOCK)
    WHERE CharID = @CurrentPrimaryCharID;

    IF ISNULL(@CurrentPrimaryStatus, 0) = 0
    BEGIN
        UPDATE dbo._PveDynAttackLock
        SET
            PrimaryCharID = @CharID,
            PrimaryJID = @JID,
            LastSeenAt = GETDATE()
        WHERE EventID = @EventID
          AND HWID = @HWID
          AND IsActive = 1;

        RETURN;
    END;

    SET @Allow = 0;
    SET @Message = 'Only one character per HWID can attack this dynamic PVE event.';

    EXEC [VanGuard].dbo._ShardManagerSendNotice @CharID, @NoticeType, @Message;

    INSERT INTO dbo._PveDynEventLog (
        EventID,
        LogType,
        Severity,
        CharID,
        JID,
        CharName,
        Details
    )
    VALUES (
        @EventID,
        'ATTACK_DENY',
        'WARN',
        @CharID,
        @JID,
        @CharName,
        CONCAT('HWID lock active. PrimaryCharID=', @CurrentPrimaryCharID, ', RefObjID=', @MonsterRefObjID)
    );

    IF @QueueDiscordOnDeny = 1
        EXEC dbo._PveDyn_QueueDiscord
            @EventID = @EventID,
            @QueueType = 'ATTACK_DENY',
            @Severity = 'WARN',
            @Title = 'Dynamic PVE HWID Lock',
            @Message = CONCAT('Denied attack for ', COALESCE(@CharName, CAST(@CharID AS varchar(32))), ' because another character on the same HWID already owns the event lock.');
END;
GO

IF OBJECT_ID('dbo._PveDyn_OnMonsterKilled', 'P') IS NOT NULL
    DROP PROCEDURE dbo._PveDyn_OnMonsterKilled;
GO

CREATE PROCEDURE dbo._PveDyn_OnMonsterKilled
    @CharID int,
    @MonsterRefObjID int
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @EventID uniqueidentifier,
        @MonsterKind varchar(16),
        @KillCount int,
        @KillTarget int,
        @WinnerCharName varchar(64);

    SELECT TOP 1
        @EventID = EventID,
        @MonsterKind = MonsterKind,
        @KillCount = KillCount,
        @KillTarget = KillTarget
    FROM dbo._PveDynActiveEvent
    WHERE Status IN ('SPAWNED', 'ACTIVE')
      AND RefObjID = @MonsterRefObjID
    ORDER BY StartedAt DESC;

    IF @EventID IS NULL
        RETURN;

    IF @MonsterKind = 'MONSTER'
    BEGIN
        UPDATE dbo._PveDynActiveEvent
        SET
            KillCount = KillCount + 1,
            Status = 'ACTIVE'
        WHERE EventID = @EventID;

        SELECT TOP 1 @WinnerCharName = CharName16
        FROM [SILKROAD_R_SHARD].dbo._Char WITH (NOLOCK)
        WHERE CharID = @CharID;

        INSERT INTO dbo._PveDynEventLog (EventID, LogType, Severity, CharID, CharName, Details)
        VALUES (@EventID, 'MONSTER_KILL', 'INFO', @CharID, @WinnerCharName, CONCAT('MonsterRefObjID=', @MonsterRefObjID));

        SELECT TOP 1
            @KillCount = KillCount,
            @KillTarget = KillTarget
        FROM dbo._PveDynActiveEvent
        WHERE EventID = @EventID;

        IF @KillCount >= @KillTarget
            EXEC dbo._PveDyn_FinishEvent
                @EventID = @EventID,
                @Result = 'SUCCESS',
                @WinnerCharID = @CharID,
                @WinnerCharName = @WinnerCharName,
                @RequestedBy = 'MONSTER_KILL';
    END;
END;
GO

IF OBJECT_ID('dbo._PveDyn_Tick', 'P') IS NOT NULL
    DROP PROCEDURE dbo._PveDyn_Tick;
GO

CREATE PROCEDURE dbo._PveDyn_Tick
    @RequestedBy varchar(64) = 'SQL'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @IsEnabled bit,
        @MinOnlineToStart int,
        @WindowStartHour tinyint,
        @WindowEndHour tinyint,
        @NextEventRollAt datetime,
        @Now datetime = GETDATE(),
        @CurrentHour tinyint = DATEPART(hour, GETDATE()),
        @OnlinePlayers int = 0,
        @ActiveEventID uniqueidentifier,
        @MonsterKind varchar(16),
        @RefObjID int,
        @StartedAt datetime,
        @ExpiresAt datetime,
        @WinnerCharID int,
        @WinnerCharName varchar(64);

    EXEC dbo._PveDyn_CaptureActivitySnapshot;

    SELECT TOP 1
        @IsEnabled = IsEnabled,
        @MinOnlineToStart = MinOnlineToStart,
        @WindowStartHour = WindowStartHour,
        @WindowEndHour = WindowEndHour,
        @NextEventRollAt = NextEventRollAt
    FROM dbo._PveDynConfig
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    IF ISNULL(@IsEnabled, 0) = 0
        RETURN;

    SELECT TOP 1
        @OnlinePlayers = OnlinePlayers
    FROM dbo._PveDynActivitySnapshot
    ORDER BY SnapshotID DESC;

    SELECT TOP 1
        @ActiveEventID = EventID,
        @MonsterKind = MonsterKind,
        @RefObjID = RefObjID,
        @StartedAt = StartedAt,
        @ExpiresAt = ExpiresAt
    FROM dbo._PveDynActiveEvent
    WHERE Status IN ('SPAWNED', 'ACTIVE')
    ORDER BY StartedAt DESC;

    IF @ActiveEventID IS NOT NULL
    BEGIN
        UPDATE dbo._PveDynActiveEvent
        SET Status = 'ACTIVE'
        WHERE EventID = @ActiveEventID
          AND Status = 'SPAWNED';

        IF @Now > @ExpiresAt
        BEGIN
            EXEC dbo._PveDyn_FinishEvent
                @EventID = @ActiveEventID,
                @Result = 'TIMEOUT',
                @RequestedBy = 'TICK_TIMEOUT';
            RETURN;
        END;

        IF @MonsterKind = 'UNIQUE'
        BEGIN
            SELECT TOP 1
                @WinnerCharID = k.CharID,
                @WinnerCharName = c.CharName16
            FROM [SILKROAD_R_SHARD].dbo._CharUniqueKill k WITH (NOLOCK)
            LEFT JOIN [SILKROAD_R_SHARD].dbo._Char c WITH (NOLOCK)
                ON c.CharID = k.CharID
            WHERE k.MobID = @RefObjID
              AND k.EventDate >= @StartedAt
            ORDER BY k.EventDate DESC;

            IF @WinnerCharID IS NOT NULL
            BEGIN
                EXEC dbo._PveDyn_FinishEvent
                    @EventID = @ActiveEventID,
                    @Result = 'SUCCESS',
                    @WinnerCharID = @WinnerCharID,
                    @WinnerCharName = @WinnerCharName,
                    @RequestedBy = 'UNIQUE_KILL_POLL';
                RETURN;
            END;
        END;

        RETURN;
    END;

    IF @NextEventRollAt IS NULL
    BEGIN
        EXEC dbo._PveDyn_RescheduleNextRoll @OnlinePlayers = @OnlinePlayers;
        RETURN;
    END;

    IF @Now < @NextEventRollAt
        RETURN;

    IF NOT (
        (@WindowStartHour <= @WindowEndHour AND @CurrentHour BETWEEN @WindowStartHour AND @WindowEndHour)
        OR (@WindowStartHour > @WindowEndHour AND (@CurrentHour >= @WindowStartHour OR @CurrentHour <= @WindowEndHour))
    )
    BEGIN
        UPDATE dbo._PveDynConfig
        SET
            NextEventRollAt = DATEADD(minute, 15, GETDATE()),
            UpdatedAt = GETDATE()
        WHERE ConfigID = (
            SELECT TOP 1 ConfigID
            FROM dbo._PveDynConfig
            WHERE IsEnabled = 1
            ORDER BY UpdatedAt DESC, ConfigID DESC
        );

        RETURN;
    END;

    IF ISNULL(@OnlinePlayers, 0) < ISNULL(@MinOnlineToStart, 10)
    BEGIN
        UPDATE dbo._PveDynConfig
        SET
            NextEventRollAt = DATEADD(minute, 10, GETDATE()),
            UpdatedAt = GETDATE()
        WHERE ConfigID = (
            SELECT TOP 1 ConfigID
            FROM dbo._PveDynConfig
            WHERE IsEnabled = 1
            ORDER BY UpdatedAt DESC, ConfigID DESC
        );

        RETURN;
    END;

    EXEC dbo._PveDyn_StartEvent @RequestedBy = @RequestedBy;
END;
GO

IF OBJECT_ID('dbo._PveDyn_ManualStart', 'P') IS NOT NULL
    DROP PROCEDURE dbo._PveDyn_ManualStart;
GO

CREATE PROCEDURE dbo._PveDyn_ManualStart
    @RequestedBy varchar(64) = 'SQL_MANUAL'
AS
BEGIN
    SET NOCOUNT ON;

    EXEC dbo._PveDyn_CaptureActivitySnapshot;

    UPDATE dbo._PveDynConfig
    SET
        NextEventRollAt = GETDATE(),
        UpdatedAt = GETDATE()
    WHERE ConfigID = (
        SELECT TOP 1 ConfigID
        FROM dbo._PveDynConfig
        ORDER BY UpdatedAt DESC, ConfigID DESC
    );

    EXEC dbo._PveDyn_StartEvent @RequestedBy = @RequestedBy;
END;
GO

IF OBJECT_ID('dbo._PveDyn_ManualFinish', 'P') IS NOT NULL
    DROP PROCEDURE dbo._PveDyn_ManualFinish;
GO

CREATE PROCEDURE dbo._PveDyn_ManualFinish
    @EventID uniqueidentifier = NULL,
    @Result varchar(16) = 'TIMEOUT',
    @RequestedBy varchar(64) = 'SQL_MANUAL'
AS
BEGIN
    SET NOCOUNT ON;

    IF @EventID IS NULL
    BEGIN
        SELECT TOP 1 @EventID = EventID
        FROM dbo._PveDynActiveEvent
        WHERE Status IN ('SPAWNED', 'ACTIVE')
        ORDER BY StartedAt DESC;
    END;

    IF @EventID IS NULL
        RETURN;

    EXEC dbo._PveDyn_FinishEvent
        @EventID = @EventID,
        @Result = @Result,
        @RequestedBy = @RequestedBy;
END;
GO

IF OBJECT_ID('dbo._PveDyn_Dashboard', 'P') IS NOT NULL
    DROP PROCEDURE dbo._PveDyn_Dashboard;
GO

CREATE PROCEDURE dbo._PveDyn_Dashboard
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1
        ConfigID,
        IsEnabled,
        MinOnlineToStart,
        LowOnlineMax,
        MediumOnlineMax,
        WindowStartHour,
        WindowEndHour,
        LowIntervalMinMinutes,
        LowIntervalMaxMinutes,
        MediumIntervalMinMinutes,
        MediumIntervalMaxMinutes,
        HighIntervalMinMinutes,
        HighIntervalMaxMinutes,
        MaxEventDurationMinutes,
        NoticeType,
        QueueDiscordOnStart,
        QueueDiscordOnFinish,
        QueueDiscordOnDeny,
        NextEventRollAt,
        LastEventStartedAt,
        LastEventFinishedAt,
        UpdatedAt,
        Notes
    FROM dbo._PveDynConfig
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    SELECT TOP 1
        EventID,
        Status,
        EventName,
        MonsterKind,
        MonsterCodeName,
        StartedAt,
        ExpiresAt,
        FinishedAt,
        RegionID,
        PosX,
        PosY,
        PosZ,
        SpawnCount,
        KillTarget,
        KillCount,
        TriggerBand,
        TriggerOnlinePlayers,
        WinnerCharID,
        WinnerCharName,
        Notes
    FROM dbo._PveDynActiveEvent
    WHERE Status IN ('SPAWNED', 'ACTIVE')
    ORDER BY StartedAt DESC;

    SELECT TOP 12
        SnapshotID,
        SnapshotAt,
        OnlinePlayers,
        SafeZonePlayers,
        JobPlayers,
        TopRegionID,
        TopRegionPlayers
    FROM dbo._PveDynActivitySnapshot
    ORDER BY SnapshotID DESC;

    SELECT TOP 20
        l.LockID,
        l.EventID,
        l.HWID,
        l.PrimaryCharID,
        c.CharName16 AS PrimaryCharName,
        l.PrimaryJID,
        l.LastSeenAt,
        l.IsActive
    FROM dbo._PveDynAttackLock l
    LEFT JOIN [SILKROAD_R_SHARD].dbo._Char c WITH (NOLOCK)
        ON c.CharID = l.PrimaryCharID
    ORDER BY l.IsActive DESC, l.LastSeenAt DESC, l.LockID DESC;

    SELECT TOP 25
        LogID,
        EventID,
        LogType,
        Severity,
        CharID,
        JID,
        CharName,
        Details,
        CreatedAt
    FROM dbo._PveDynEventLog
    ORDER BY LogID DESC;

    SELECT TOP 25
        QueueID,
        EventID,
        QueueType,
        Severity,
        Title,
        Message,
        Status,
        AttemptCount,
        LastAttemptAt,
        ProcessedAt,
        LastError,
        CreatedAt
    FROM dbo._PveDynDiscordQueue
    ORDER BY QueueID DESC;
END;
GO
