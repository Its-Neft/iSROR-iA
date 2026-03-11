USE [SILKROAD_R_SYSTEMS];
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('dbo._BrRumble_DiscordQueue_Dequeue', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_DiscordQueue_Dequeue;
GO

CREATE PROCEDURE dbo._BrRumble_DiscordQueue_Dequeue
    @Take int = 10
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH next_items AS (
        SELECT TOP (@Take) QueueID
        FROM dbo._BrRumbleDiscordQueue WITH (ROWLOCK, READPAST, UPDLOCK)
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
    FROM dbo._BrRumbleDiscordQueue q
    JOIN next_items n
        ON n.QueueID = q.QueueID;
END;
GO

IF OBJECT_ID('dbo._BrRumble_DiscordQueue_MarkDone', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_DiscordQueue_MarkDone;
GO

CREATE PROCEDURE dbo._BrRumble_DiscordQueue_MarkDone
    @QueueID bigint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo._BrRumbleDiscordQueue
    SET
        Status = 'DONE',
        ProcessedAt = GETDATE(),
        LastError = NULL
    WHERE QueueID = @QueueID;
END;
GO

IF OBJECT_ID('dbo._BrRumble_DiscordQueue_MarkFailed', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_DiscordQueue_MarkFailed;
GO

CREATE PROCEDURE dbo._BrRumble_DiscordQueue_MarkFailed
    @QueueID bigint,
    @ErrorMessage nvarchar(1000)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo._BrRumbleDiscordQueue
    SET
        Status = CASE WHEN AttemptCount >= 5 THEN 'FAILED' ELSE 'PENDING' END,
        ProcessedAt = CASE WHEN AttemptCount >= 5 THEN GETDATE() ELSE NULL END,
        LastError = LEFT(@ErrorMessage, 1000)
    WHERE QueueID = @QueueID;
END;
GO

IF OBJECT_ID('dbo._BrRumble_QueueDiscord', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_QueueDiscord;
GO

CREATE PROCEDURE dbo._BrRumble_QueueDiscord
    @EventID uniqueidentifier = NULL,
    @QueueType varchar(32),
    @Severity varchar(16),
    @Title varchar(128),
    @Message nvarchar(1000)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo._BrRumbleDiscordQueue (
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

IF OBJECT_ID('dbo._BrRumble_RecalcEventCounts', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_RecalcEventCounts;
GO

CREATE PROCEDURE dbo._BrRumble_RecalcEventCounts
    @EventID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @RegisteredCount int = 0,
        @AliveCount int = 0,
        @CalledCount int = 0,
        @QueueCount int = 0;

    SELECT
        @RegisteredCount = COUNT(*),
        @AliveCount = SUM(CASE WHEN EntryStatus = 'ACTIVE' THEN 1 ELSE 0 END),
        @CalledCount = SUM(CASE WHEN CalledAt IS NOT NULL THEN 1 ELSE 0 END),
        @QueueCount = SUM(CASE WHEN EntryStatus IN ('REGISTERED', 'QUEUED') THEN 1 ELSE 0 END)
    FROM dbo._BrRumbleEntry
    WHERE EventID = @EventID;

    UPDATE dbo._BrRumbleEvent
    SET
        RegisteredCount = ISNULL(@RegisteredCount, 0),
        AliveCount = ISNULL(@AliveCount, 0),
        CalledCount = ISNULL(@CalledCount, 0),
        QueueCount = ISNULL(@QueueCount, 0)
    WHERE EventID = @EventID;
END;
GO

IF OBJECT_ID('dbo._BrRumble_IsRegistered', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_IsRegistered;
GO

CREATE PROCEDURE dbo._BrRumble_IsRegistered
    @CharID int
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @EventID uniqueidentifier;

    SELECT TOP 1 @EventID = EventID
    FROM dbo._BrRumbleEvent
    WHERE Status = 'REG_OPEN'
    ORDER BY OpenedAt DESC;

    IF @EventID IS NULL
        RETURN 0;

    IF EXISTS (
        SELECT 1
        FROM dbo._BrRumbleEntry
        WHERE EventID = @EventID
          AND CharID = @CharID
          AND EntryStatus = 'REGISTERED'
    )
        RETURN 1;

    RETURN 0;
END;
GO

IF OBJECT_ID('dbo._BrRumble_OpenRegistration', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_OpenRegistration;
GO

CREATE PROCEDURE dbo._BrRumble_OpenRegistration
    @RequestedBy varchar(64) = 'SQL_AUTO'
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM dbo._BrRumbleEvent
        WHERE Status IN ('REG_OPEN', 'RUNNING')
    )
        RETURN;

    DECLARE
        @IsEnabled bit,
        @RegistrationDurationMinutes int,
        @NoticeType tinyint,
        @QueueDiscordOnOpen bit,
        @RegistrationEventID int,
        @EventID uniqueidentifier = NEWID(),
        @Message varchar(512);

    SELECT TOP 1
        @IsEnabled = IsEnabled,
        @RegistrationDurationMinutes = RegistrationDurationMinutes,
        @NoticeType = NoticeType,
        @QueueDiscordOnOpen = QueueDiscordOnOpen,
        @RegistrationEventID = RegistrationEventID
    FROM dbo._BrRumbleConfig
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    IF ISNULL(@IsEnabled, 0) = 0
        RETURN;

    INSERT INTO dbo._BrRumbleEvent (
        EventID,
        EventName,
        Status,
        OpenedAt,
        RegistrationClosesAt,
        RequestedBy,
        Notes
    )
    VALUES (
        @EventID,
        'Battle Royal Rumble',
        'REG_OPEN',
        GETDATE(),
        DATEADD(minute, ISNULL(@RegistrationDurationMinutes, 10), GETDATE()),
        @RequestedBy,
        CONCAT('Registration opened by ', @RequestedBy)
    );

    UPDATE dbo._BrRumbleConfig
    SET
        RegistrationOpen = 1,
        LastEventOpenedAt = GETDATE(),
        UpdatedAt = GETDATE()
    WHERE ConfigID = (
        SELECT TOP 1 ConfigID
        FROM dbo._BrRumbleConfig
        ORDER BY UpdatedAt DESC, ConfigID DESC
    );

    SET @Message = CONCAT('[BR] Registration is open. EventID ', @RegistrationEventID, '. Battle starts in ', @RegistrationDurationMinutes, ' minutes.');
    EXEC [VanGuard].dbo._ShardManagerSendNotice 0, @NoticeType, @Message;

    INSERT INTO dbo._BrRumbleLog (EventID, LogType, Severity, Details)
    VALUES (@EventID, 'REG_OPEN', 'INFO', @Message);

    IF @QueueDiscordOnOpen = 1
        EXEC dbo._BrRumble_QueueDiscord
            @EventID = @EventID,
            @QueueType = 'REG_OPEN',
            @Severity = 'INFO',
            @Title = 'Battle Royal Registration',
            @Message = @Message;
END;
GO

IF OBJECT_ID('dbo._BrRumble_RegisterToggle', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_RegisterToggle;
GO

CREATE PROCEDURE dbo._BrRumble_RegisterToggle
    @CharID int,
    @RequestedBy varchar(64) = 'SQL'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @EventID uniqueidentifier,
        @MaxPlayers int,
        @MinLevel int,
        @NoticeType tinyint,
        @QueueDiscordOnViolation bit,
        @CharName varchar(64),
        @Level int,
        @JID int,
        @MyIP varchar(64),
        @MyHWID varchar(256),
        @AlreadyEntryID bigint,
        @Message varchar(512),
        @CurrentCount int = 0;

    SELECT TOP 1 @EventID = EventID
    FROM dbo._BrRumbleEvent
    WHERE Status = 'REG_OPEN'
    ORDER BY OpenedAt DESC;

    IF @EventID IS NULL
    BEGIN
        EXEC [VanGuard].dbo._ShardManagerSendNotice @CharID, 3, 'Battle Royal registration is not open.';
        RETURN 0;
    END;

    SELECT TOP 1
        @MaxPlayers = MaxPlayers,
        @MinLevel = MinLevel,
        @NoticeType = NoticeType,
        @QueueDiscordOnViolation = QueueDiscordOnViolation
    FROM dbo._BrRumbleConfig
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    SELECT TOP 1
        @CharName = c.CharName16,
        @Level = c.CurLevel
    FROM [SILKROAD_R_SHARD].dbo._Char c WITH (NOLOCK)
    WHERE c.CharID = @CharID;

    SELECT TOP 1
        @JID = o.JID,
        @MyIP = NULLIF(LTRIM(RTRIM(o.IP)), ''),
        @MyHWID = NULLIF(LTRIM(RTRIM(o.HWID)), '')
    FROM [VanGuard].dbo._GameServerOnlinePlayerStatus o WITH (NOLOCK)
    WHERE o.CharID = @CharID
      AND o.Status = 1;

    IF @CharName IS NULL OR @JID IS NULL
    BEGIN
        EXEC [VanGuard].dbo._ShardManagerSendNotice @CharID, ISNULL(@NoticeType, 3), 'You must be online to register for Battle Royal.';
        RETURN 0;
    END;

    IF ISNULL(@Level, 0) < ISNULL(@MinLevel, 90)
    BEGIN
        SET @Message = CONCAT('You need level ', @MinLevel, ' to register for Battle Royal.');
        EXEC [VanGuard].dbo._ShardManagerSendNotice @CharID, @NoticeType, @Message;
        RETURN 0;
    END;

    SELECT TOP 1 @AlreadyEntryID = EntryID
    FROM dbo._BrRumbleEntry
    WHERE EventID = @EventID
      AND CharID = @CharID
      AND EntryStatus = 'REGISTERED';

    IF @AlreadyEntryID IS NOT NULL
    BEGIN
        DELETE FROM dbo._BrRumbleEntry
        WHERE EntryID = @AlreadyEntryID;

        EXEC dbo._BrRumble_RecalcEventCounts @EventID = @EventID;
        EXEC [VanGuard].dbo._ShardManagerSendNotice @CharID, @NoticeType, 'Battle Royal registration cancelled.';
        RETURN 0;
    END;

    SELECT @CurrentCount = COUNT(*)
    FROM dbo._BrRumbleEntry
    WHERE EventID = @EventID
      AND EntryStatus = 'REGISTERED';

    IF ISNULL(@CurrentCount, 0) >= ISNULL(@MaxPlayers, 30)
    BEGIN
        EXEC [VanGuard].dbo._ShardManagerSendNotice @CharID, @NoticeType, 'Battle Royal is full.';
        RETURN 0;
    END;

    IF EXISTS (
        SELECT 1
        FROM dbo._BrRumbleEntry e
        WHERE e.EventID = @EventID
          AND e.EntryStatus = 'REGISTERED'
          AND (
                (@MyIP IS NOT NULL AND e.IPAddress = @MyIP)
             OR (@MyHWID IS NOT NULL AND e.HWID = @MyHWID)
          )
    )
    BEGIN
        SET @Message = 'Another account with the same IP or HWID is already registered.';
        EXEC [VanGuard].dbo._ShardManagerSendNotice @CharID, @NoticeType, @Message;

        INSERT INTO dbo._BrRumbleLog (EventID, CharID, JID, CharName, LogType, Severity, Details)
        VALUES (@EventID, @CharID, @JID, @CharName, 'REGISTER_DENY', 'WARN', @Message);

        IF @QueueDiscordOnViolation = 1
            EXEC dbo._BrRumble_QueueDiscord
                @EventID = @EventID,
                @QueueType = 'REGISTER_DENY',
                @Severity = 'WARN',
                @Title = 'Battle Royal duplicate registration',
                @Message = CONCAT(@CharName, ' denied because another IP/HWID match is already registered.');

        RETURN 0;
    END;

    INSERT INTO dbo._BrRumbleEntry (
        EventID,
        CharID,
        JID,
        CharName,
        HWID,
        IPAddress,
        EntryStatus,
        Notes
    )
    VALUES (
        @EventID,
        @CharID,
        @JID,
        @CharName,
        @MyHWID,
        @MyIP,
        'REGISTERED',
        CONCAT('Registered by ', @RequestedBy)
    );

    EXEC dbo._BrRumble_RecalcEventCounts @EventID = @EventID;
    EXEC [VanGuard].dbo._ShardManagerSendNotice @CharID, @NoticeType, 'Battle Royal registration confirmed.';

    INSERT INTO dbo._BrRumbleLog (EventID, CharID, JID, CharName, LogType, Severity, Details)
    VALUES (@EventID, @CharID, @JID, @CharName, 'REGISTER_OK', 'INFO', 'Player registered.');

    RETURN 1;
END;
GO

IF OBJECT_ID('dbo._BrRumble_CallQueuedEntrants', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_CallQueuedEntrants;
GO

CREATE PROCEDURE dbo._BrRumble_CallQueuedEntrants
    @EventID uniqueidentifier,
    @Take int = 1,
    @RequestedBy varchar(64) = 'SQL'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @NoticeType tinyint,
        @EntryIntervalSeconds int,
        @ArenaRegionID smallint,
        @ArenaWorldID smallint,
        @ArenaWorldLayerID smallint,
        @ArenaPos1X float,
        @ArenaPos1Y float,
        @ArenaPos1Z float,
        @ArenaPos2X float,
        @ArenaPos2Y float,
        @ArenaPos2Z float,
        @ArenaEntryX float,
        @ArenaEntryY float,
        @ArenaEntryZ float,
        @AlreadyCalled int,
        @EntryID bigint,
        @CharID int,
        @QueuePosition int,
        @CharName varchar(64),
        @TargetX float,
        @TargetY float,
        @TargetZ float,
        @IsOnline int,
        @Message varchar(512);

    SELECT TOP 1
        @NoticeType = NoticeType,
        @EntryIntervalSeconds = EntryIntervalSeconds,
        @ArenaRegionID = ArenaRegionID,
        @ArenaWorldID = ArenaWorldID,
        @ArenaWorldLayerID = ArenaWorldLayerID,
        @ArenaPos1X = ArenaPos1X,
        @ArenaPos1Y = ArenaPos1Y,
        @ArenaPos1Z = ArenaPos1Z,
        @ArenaPos2X = ArenaPos2X,
        @ArenaPos2Y = ArenaPos2Y,
        @ArenaPos2Z = ArenaPos2Z,
        @ArenaEntryX = ArenaEntryX,
        @ArenaEntryY = ArenaEntryY,
        @ArenaEntryZ = ArenaEntryZ
    FROM dbo._BrRumbleConfig
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    WHILE @Take > 0
    BEGIN
        SELECT TOP 1
            @EntryID = EntryID,
            @CharID = CharID,
            @QueuePosition = QueuePosition,
            @CharName = CharName
        FROM dbo._BrRumbleEntry
        WHERE EventID = @EventID
          AND EntryStatus IN ('QUEUED', 'REGISTERED')
        ORDER BY ISNULL(QueuePosition, 999999), RegisteredAt, EntryID;

        IF @EntryID IS NULL
            BREAK;

        SELECT TOP 1 @AlreadyCalled = CalledCount
        FROM dbo._BrRumbleEvent
        WHERE EventID = @EventID;

        IF ISNULL(@AlreadyCalled, 0) = 0
        BEGIN
            SET @TargetX = @ArenaPos1X;
            SET @TargetY = @ArenaPos1Y;
            SET @TargetZ = @ArenaPos1Z;
        END
        ELSE IF ISNULL(@AlreadyCalled, 0) = 1
        BEGIN
            SET @TargetX = @ArenaPos2X;
            SET @TargetY = @ArenaPos2Y;
            SET @TargetZ = @ArenaPos2Z;
        END
        ELSE
        BEGIN
            SET @TargetX = @ArenaEntryX;
            SET @TargetY = @ArenaEntryY;
            SET @TargetZ = @ArenaEntryZ;
        END;

        SELECT TOP 1 @IsOnline = Status
        FROM [VanGuard].dbo._GameServerOnlinePlayerStatus WITH (NOLOCK)
        WHERE CharID = @CharID;

        IF ISNULL(@IsOnline, 0) = 0
        BEGIN
            UPDATE dbo._BrRumbleEntry
            SET
                EntryStatus = 'FORFEIT',
                EliminatedAt = GETDATE(),
                Notes = LEFT(COALESCE(Notes + N' | ', N'') + N'Offline when called by ' + @RequestedBy, 1000)
            WHERE EntryID = @EntryID;

            INSERT INTO dbo._BrRumbleLog (EventID, CharID, CharName, LogType, Severity, Details)
            VALUES (@EventID, @CharID, @CharName, 'CALL_MISS', 'WARN', 'Entrant was offline when called.');

            SET @EntryID = NULL;
            SET @Take = @Take - 1;
            CONTINUE;
        END;

        UPDATE dbo._BrRumbleEntry
        SET
            EntryStatus = 'ACTIVE',
            CalledAt = GETDATE(),
            Notes = LEFT(COALESCE(Notes + N' | ', N'') + N'Called to arena by ' + @RequestedBy, 1000)
        WHERE EntryID = @EntryID;

        EXEC [VanGuard].dbo._ShardManagerTeleportPlayer
            @CharID = @CharID,
            @RegionID = @ArenaRegionID,
            @X = @TargetX,
            @Y = @TargetY,
            @Z = @TargetZ,
            @WorldID = @ArenaWorldID,
            @WorldLayerID = @ArenaWorldLayerID;

        IF (ISNULL(@QueuePosition, 1) % 2) = 1
            EXEC [VanGuard].dbo._ShardManagerEventSuit_AssignRedTeam @CharID = @CharID;
        ELSE
            EXEC [VanGuard].dbo._ShardManagerEventSuit_AssignBlueTeam @CharID = @CharID;

        SET @Message = CONCAT('[BR] Entrant #', ISNULL(@QueuePosition, 0), ': ', @CharName, ' enters the arena!');
        EXEC [VanGuard].dbo._ShardManagerSendNotice 0, @NoticeType, @Message;
        EXEC [VanGuard].dbo._ShardManagerSendLogOrChatMessage @CharID, 0, 'You have entered Battle Royal.', 14403995;

        INSERT INTO dbo._BrRumbleLog (EventID, CharID, CharName, LogType, Severity, Details)
        VALUES (@EventID, @CharID, @CharName, 'ENTRANT_CALL', 'INFO', @Message);

        SET @EntryID = NULL;
        SET @Take = @Take - 1;
    END;

    EXEC dbo._BrRumble_RecalcEventCounts @EventID = @EventID;

    UPDATE dbo._BrRumbleEvent
    SET NextEntryAt = CASE
            WHEN EXISTS (
                SELECT 1
                FROM dbo._BrRumbleEntry
                WHERE EventID = @EventID
                  AND EntryStatus IN ('QUEUED', 'REGISTERED')
            )
            THEN DATEADD(second, ISNULL(@EntryIntervalSeconds, 60), GETDATE())
            ELSE NULL
        END
    WHERE EventID = @EventID;
END;
GO

IF OBJECT_ID('dbo._BrRumble_StartEvent', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_StartEvent;
GO

CREATE PROCEDURE dbo._BrRumble_StartEvent
    @RequestedBy varchar(64) = 'SQL'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @EventID uniqueidentifier,
        @MinPlayersToStart int,
        @InitialEntrants int,
        @NoticeType tinyint,
        @QueueDiscordOnStart bit,
        @EventCooldownMinutes int,
        @ArenaRegionID smallint,
        @ArenaWorldID smallint,
        @RegisteredCount int = 0,
        @Message varchar(512);

    SELECT TOP 1 @EventID = EventID
    FROM dbo._BrRumbleEvent
    WHERE Status = 'REG_OPEN'
    ORDER BY OpenedAt DESC;

    IF @EventID IS NULL
        RETURN;

    SELECT TOP 1
        @MinPlayersToStart = MinPlayersToStart,
        @InitialEntrants = InitialEntrants,
        @NoticeType = NoticeType,
        @QueueDiscordOnStart = QueueDiscordOnStart,
        @EventCooldownMinutes = EventCooldownMinutes,
        @ArenaRegionID = ArenaRegionID,
        @ArenaWorldID = ArenaWorldID
    FROM dbo._BrRumbleConfig
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    EXEC dbo._BrRumble_RecalcEventCounts @EventID = @EventID;

    SELECT TOP 1 @RegisteredCount = RegisteredCount
    FROM dbo._BrRumbleEvent
    WHERE EventID = @EventID;

    IF ISNULL(@ArenaRegionID, 0) = 0 AND ISNULL(@ArenaWorldID, 0) = 0
    BEGIN
        UPDATE dbo._BrRumbleEvent
        SET
            Status = 'CANCELLED',
            FinishedAt = GETDATE(),
            Notes = LEFT(COALESCE(Notes + N' | ', N'') + N'Arena coordinates not configured.', 1000)
        WHERE EventID = @EventID;

        UPDATE dbo._BrRumbleConfig
        SET
            RegistrationOpen = 0,
            LastEventFinishedAt = GETDATE(),
            NextAutoOpenAt = DATEADD(minute, ISNULL(@EventCooldownMinutes, 120), GETDATE()),
            UpdatedAt = GETDATE()
        WHERE ConfigID = (
            SELECT TOP 1 ConfigID
            FROM dbo._BrRumbleConfig
            ORDER BY UpdatedAt DESC, ConfigID DESC
        );

        EXEC [VanGuard].dbo._ShardManagerSendNotice 0, @NoticeType, '[BR] Event cancelled. Arena coordinates are not configured.';
        RETURN;
    END;

    IF ISNULL(@RegisteredCount, 0) < ISNULL(@MinPlayersToStart, 6)
    BEGIN
        UPDATE dbo._BrRumbleEvent
        SET
            Status = 'CANCELLED',
            FinishedAt = GETDATE(),
            Notes = LEFT(COALESCE(Notes + N' | ', N'') + N'Not enough players to start.', 1000)
        WHERE EventID = @EventID;

        UPDATE dbo._BrRumbleConfig
        SET
            RegistrationOpen = 0,
            LastEventFinishedAt = GETDATE(),
            NextAutoOpenAt = DATEADD(minute, ISNULL(@EventCooldownMinutes, 120), GETDATE()),
            UpdatedAt = GETDATE()
        WHERE ConfigID = (
            SELECT TOP 1 ConfigID
            FROM dbo._BrRumbleConfig
            ORDER BY UpdatedAt DESC, ConfigID DESC
        );

        SET @Message = CONCAT('[BR] Event cancelled. Need at least ', @MinPlayersToStart, ' players.');
        EXEC [VanGuard].dbo._ShardManagerSendNotice 0, @NoticeType, @Message;

        INSERT INTO dbo._BrRumbleLog (EventID, LogType, Severity, Details)
        VALUES (@EventID, 'START_CANCEL', 'WARN', @Message);

        RETURN;
    END;

    ;WITH ordered_entries AS (
        SELECT
            EntryID,
            ROW_NUMBER() OVER (ORDER BY CHECKSUM(NEWID()), EntryID) AS QueuePosition
        FROM dbo._BrRumbleEntry
        WHERE EventID = @EventID
          AND EntryStatus = 'REGISTERED'
    )
    UPDATE e
    SET
        QueuePosition = o.QueuePosition,
        EntryStatus = 'QUEUED',
        Notes = LEFT(COALESCE(e.Notes + N' | ', N'') + N'Queued for live event by ' + @RequestedBy, 1000)
    FROM dbo._BrRumbleEntry e
    JOIN ordered_entries o
        ON o.EntryID = e.EntryID;

    UPDATE dbo._BrRumbleEvent
    SET
        Status = 'RUNNING',
        StartedAt = GETDATE(),
        NextEntryAt = DATEADD(second, 60, GETDATE()),
        Notes = LEFT(COALESCE(Notes + N' | ', N'') + N'Started by ' + @RequestedBy, 1000)
    WHERE EventID = @EventID;

    UPDATE dbo._BrRumbleConfig
    SET
        RegistrationOpen = 0,
        LastEventStartedAt = GETDATE(),
        UpdatedAt = GETDATE()
    WHERE ConfigID = (
        SELECT TOP 1 ConfigID
        FROM dbo._BrRumbleConfig
        ORDER BY UpdatedAt DESC, ConfigID DESC
    );

    EXEC dbo._BrRumble_CallQueuedEntrants
        @EventID = @EventID,
        @Take = ISNULL(@InitialEntrants, 2),
        @RequestedBy = 'BR_START';

    EXEC dbo._BrRumble_RecalcEventCounts @EventID = @EventID;

    SET @Message = CONCAT('[BR] Battle Royal started with ', @RegisteredCount, ' registered players.');
    EXEC [VanGuard].dbo._ShardManagerSendNotice 0, @NoticeType, @Message;

    INSERT INTO dbo._BrRumbleLog (EventID, LogType, Severity, Details)
    VALUES (@EventID, 'START_OK', 'INFO', @Message);

    IF @QueueDiscordOnStart = 1
        EXEC dbo._BrRumble_QueueDiscord
            @EventID = @EventID,
            @QueueType = 'START_OK',
            @Severity = 'INFO',
            @Title = 'Battle Royal started',
            @Message = @Message;
END;
GO

IF OBJECT_ID('dbo._BrRumble_MarkEliminated', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_MarkEliminated;
GO

CREATE PROCEDURE dbo._BrRumble_MarkEliminated
    @CharID int,
    @Reason varchar(16),
    @KilledByCharID int = NULL,
    @RequestedBy varchar(64) = 'SQL'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @EventID uniqueidentifier,
        @EntryID bigint,
        @CharName varchar(64),
        @JID int,
        @NoticeType tinyint,
        @RefillDelaySeconds int,
        @QueueDiscordOnViolation bit,
        @KillerName varchar(64),
        @AliveCount int,
        @QueueCount int,
        @Message varchar(512),
        @NewStatus varchar(16);

    SET @NewStatus = CASE WHEN @Reason = 'DISCONNECT' THEN 'FORFEIT' ELSE 'ELIMINATED' END;

    SELECT TOP 1
        @EventID = e.EventID,
        @EntryID = e.EntryID,
        @CharName = e.CharName,
        @JID = e.JID
    FROM dbo._BrRumbleEntry e
    JOIN dbo._BrRumbleEvent ev
        ON ev.EventID = e.EventID
    WHERE ev.Status = 'RUNNING'
      AND e.CharID = @CharID
      AND e.EntryStatus = 'ACTIVE'
    ORDER BY ev.StartedAt DESC;

    IF @EntryID IS NULL
        RETURN;

    SELECT TOP 1
        @NoticeType = NoticeType,
        @RefillDelaySeconds = RefillDelaySeconds,
        @QueueDiscordOnViolation = QueueDiscordOnViolation
    FROM dbo._BrRumbleConfig
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    SELECT TOP 1 @KillerName = CharName16
    FROM [SILKROAD_R_SHARD].dbo._Char WITH (NOLOCK)
    WHERE CharID = @KilledByCharID;

    UPDATE dbo._BrRumbleEntry
    SET
        EntryStatus = @NewStatus,
        EliminatedAt = GETDATE(),
        EliminatedByCharID = @KilledByCharID,
        EliminatedByCharName = @KillerName,
        Notes = LEFT(COALESCE(Notes + N' | ', N'') + N'Eliminated by ' + @RequestedBy + N' reason ' + @Reason, 1000)
    WHERE EntryID = @EntryID;

    IF @KilledByCharID IS NOT NULL
    BEGIN
        UPDATE dbo._BrRumbleEntry
        SET KillCount = KillCount + 1
        WHERE EventID = @EventID
          AND CharID = @KilledByCharID
          AND EntryStatus = 'ACTIVE';
    END;

    EXEC [VanGuard].dbo._ShardManagerEventSuit_Remove @CharID = @CharID;
    EXEC [VanGuard].dbo._ShardManagerTeleportPlayerToTown @CharID = @CharID;

    SET @Message = CASE
        WHEN @KilledByCharID IS NOT NULL THEN CONCAT('[BR] ', @CharName, ' was eliminated by ', COALESCE(@KillerName, CAST(@KilledByCharID AS varchar(32))), '.')
        ELSE CONCAT('[BR] ', @CharName, ' was eliminated (', @Reason, ').')
    END;

    EXEC [VanGuard].dbo._ShardManagerSendNotice 0, @NoticeType, @Message;

    INSERT INTO dbo._BrRumbleLog (EventID, CharID, JID, CharName, LogType, Severity, Details)
    VALUES (
        @EventID,
        @CharID,
        @JID,
        @CharName,
        'ELIMINATION',
        CASE WHEN @Reason = 'DISCONNECT' THEN 'WARN' ELSE 'INFO' END,
        @Message
    );

    IF @Reason = 'DISCONNECT' AND @QueueDiscordOnViolation = 1
        EXEC dbo._BrRumble_QueueDiscord
            @EventID = @EventID,
            @QueueType = 'DISCONNECT',
            @Severity = 'WARN',
            @Title = 'Battle Royal disconnect',
            @Message = @Message;

    EXEC dbo._BrRumble_RecalcEventCounts @EventID = @EventID;

    SELECT TOP 1
        @AliveCount = AliveCount,
        @QueueCount = QueueCount
    FROM dbo._BrRumbleEvent
    WHERE EventID = @EventID;

    IF ISNULL(@QueueCount, 0) > 0 AND ISNULL(@AliveCount, 0) < 2
    BEGIN
        UPDATE dbo._BrRumbleEvent
        SET NextEntryAt = DATEADD(second, ISNULL(@RefillDelaySeconds, 10), GETDATE())
        WHERE EventID = @EventID;
    END;

    IF ISNULL(@AliveCount, 0) <= 1 AND ISNULL(@QueueCount, 0) = 0
    BEGIN
        EXEC dbo._BrRumble_FinishEvent
            @EventID = @EventID,
            @RequestedBy = CONCAT('ELIMINATION_', @Reason),
            @Reason = CASE WHEN ISNULL(@AliveCount, 0) = 0 THEN 'TIEBREAK' ELSE 'WINNER' END;
    END;
END;
GO

IF OBJECT_ID('dbo._BrRumble_ProcessKill', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_ProcessKill;
GO

CREATE PROCEDURE dbo._BrRumble_ProcessKill
    @KillerCharID int,
    @KilledCharID int,
    @RegionID int = NULL,
    @WorldID smallint = NULL
AS
BEGIN
    SET NOCOUNT ON;

    EXEC dbo._BrRumble_MarkEliminated
        @CharID = @KilledCharID,
        @Reason = 'KILL',
        @KilledByCharID = @KillerCharID,
        @RequestedBy = 'PVP_KILL';
END;
GO

IF OBJECT_ID('dbo._BrRumble_ProcessDeath', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_ProcessDeath;
GO

CREATE PROCEDURE dbo._BrRumble_ProcessDeath
    @CharID int,
    @WorldID smallint = NULL,
    @LayerID smallint = NULL
AS
BEGIN
    SET NOCOUNT ON;

    EXEC dbo._BrRumble_MarkEliminated
        @CharID = @CharID,
        @Reason = 'DEATH',
        @RequestedBy = 'PLAYER_DIE';
END;
GO

IF OBJECT_ID('dbo._BrRumble_ProcessDisconnect', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_ProcessDisconnect;
GO

CREATE PROCEDURE dbo._BrRumble_ProcessDisconnect
    @CharID int
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @EventID uniqueidentifier,
        @EntryID bigint,
        @EntryStatus varchar(16),
        @RefillDelaySeconds int = 10,
        @AliveCount int,
        @QueueCount int;

    SELECT TOP 1
        @EventID = e.EventID,
        @EntryID = e.EntryID,
        @EntryStatus = e.EntryStatus
    FROM dbo._BrRumbleEntry e
    JOIN dbo._BrRumbleEvent ev
        ON ev.EventID = e.EventID
    WHERE e.CharID = @CharID
      AND ev.Status IN ('REG_OPEN', 'RUNNING')
      AND e.EntryStatus IN ('REGISTERED', 'QUEUED', 'ACTIVE')
    ORDER BY ev.OpenedAt DESC;

    IF @EntryID IS NULL
        RETURN;

    IF @EntryStatus = 'ACTIVE'
    BEGIN
        EXEC dbo._BrRumble_MarkEliminated
            @CharID = @CharID,
            @Reason = 'DISCONNECT',
            @RequestedBy = 'DISCONNECT';
        RETURN;
    END;

    UPDATE dbo._BrRumbleEntry
    SET
        EntryStatus = 'FORFEIT',
        EliminatedAt = GETDATE(),
        Notes = LEFT(COALESCE(Notes + N' | ', N'') + N'Disconnected before entry.', 1000)
    WHERE EntryID = @EntryID;

    EXEC dbo._BrRumble_RecalcEventCounts @EventID = @EventID;

    SELECT TOP 1 @RefillDelaySeconds = RefillDelaySeconds
    FROM dbo._BrRumbleConfig
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    SELECT TOP 1
        @AliveCount = AliveCount,
        @QueueCount = QueueCount
    FROM dbo._BrRumbleEvent
    WHERE EventID = @EventID;

    IF EXISTS (SELECT 1 FROM dbo._BrRumbleEvent WHERE EventID = @EventID AND Status = 'RUNNING')
       AND ISNULL(@QueueCount, 0) > 0
       AND ISNULL(@AliveCount, 0) < 2
    BEGIN
        UPDATE dbo._BrRumbleEvent
        SET NextEntryAt = DATEADD(second, ISNULL(@RefillDelaySeconds, 10), GETDATE())
        WHERE EventID = @EventID;
    END;
END;
GO

IF OBJECT_ID('dbo._BrRumble_ControlTeleport', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_ControlTeleport;
GO

CREATE PROCEDURE dbo._BrRumble_ControlTeleport
    @CharID int,
    @Allow bit OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @EventID uniqueidentifier,
        @NoticeType tinyint = 3,
        @QueueDiscordOnViolation bit = 1;

    SET @Allow = 1;

    SELECT TOP 1
        @EventID = e.EventID
    FROM dbo._BrRumbleEntry e
    JOIN dbo._BrRumbleEvent ev
        ON ev.EventID = e.EventID
    WHERE ev.Status = 'RUNNING'
      AND e.CharID = @CharID
      AND e.EntryStatus IN ('ACTIVE', 'QUEUED')
    ORDER BY ev.StartedAt DESC;

    IF @EventID IS NULL
        RETURN;

    SELECT TOP 1
        @NoticeType = NoticeType,
        @QueueDiscordOnViolation = QueueDiscordOnViolation
    FROM dbo._BrRumbleConfig
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    SET @Allow = 0;
    EXEC [VanGuard].dbo._ShardManagerSendNotice @CharID, @NoticeType, 'Teleport is locked while you are in Battle Royal.';

    INSERT INTO dbo._BrRumbleLog (EventID, CharID, LogType, Severity, Details)
    VALUES (@EventID, @CharID, 'TELEPORT_DENY', 'WARN', 'Teleport blocked during Battle Royal.');

    IF @QueueDiscordOnViolation = 1
        EXEC dbo._BrRumble_QueueDiscord
            @EventID = @EventID,
            @QueueType = 'TELEPORT_DENY',
            @Severity = 'WARN',
            @Title = 'Battle Royal teleport blocked',
            @Message = CONCAT('CharID ', @CharID, ' attempted to teleport during Battle Royal.');
END;
GO

IF OBJECT_ID('dbo._BrRumble_ApplyRewards', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_ApplyRewards;
GO

CREATE PROCEDURE dbo._BrRumble_ApplyRewards
    @EventID uniqueidentifier
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @PlaceNo int,
        @RewardCharID int,
        @RewardCharName varchar(64),
        @ItemCodeName128 varchar(128),
        @ItemCount int,
        @ArenaCoinCount int,
        @VipPoints int,
        @PortalJID int,
        @RewardName varchar(64),
        @RewardMessage varchar(512);

    DECLARE reward_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT PlaceNo, RewardName, ItemCodeName128, ItemCount, ArenaCoinCount, VipPoints
        FROM dbo._BrRumbleRewardConfig
        WHERE IsEnabled = 1
        ORDER BY PlaceNo;

    OPEN reward_cursor;
    FETCH NEXT FROM reward_cursor INTO @PlaceNo, @RewardName, @ItemCodeName128, @ItemCount, @ArenaCoinCount, @VipPoints;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @RewardCharID = NULL;
        SET @RewardCharName = NULL;
        SET @PortalJID = NULL;

        SELECT TOP 1
            @RewardCharID = CharID,
            @RewardCharName = CharName
        FROM dbo._BrRumbleEntry
        WHERE EventID = @EventID
          AND Placement = @PlaceNo
        ORDER BY EntryID;

        IF @RewardCharID IS NOT NULL
        BEGIN
            IF @ItemCodeName128 IS NOT NULL AND ISNULL(@ItemCount, 0) > 0
                EXEC [VanGuard].dbo._ShardManagerAddItem @RewardCharID, 0, @ItemCodeName128, @ItemCount, 0, 0;

            IF ISNULL(@ArenaCoinCount, 0) > 0
                EXEC [VanGuard].dbo._ShardManagerAddItem @RewardCharID, 0, 'ITEM_ETC_ARENA_COIN', @ArenaCoinCount, 0, 0;

            IF ISNULL(@VipPoints, 0) > 0
            BEGIN
                SELECT TOP 1 @PortalJID = tu.PortalJID
                FROM [SILKROAD_R_SHARD].dbo._User su WITH (NOLOCK)
                JOIN [SILKROAD_R_ACCOUNT].dbo.TB_User tu WITH (NOLOCK)
                    ON tu.JID = su.UserJID
                WHERE su.CharID = @RewardCharID;

                IF @PortalJID IS NOT NULL
                BEGIN
                    UPDATE [SILKROAD_R_SYSTEMS].dbo._RefVIPSystem
                    SET Points = Points + @VipPoints
                    WHERE PortalJID = @PortalJID;
                END;
            END;

            SET @RewardMessage = CONCAT(
                '[BR] ', @RewardName, ': ', @RewardCharName,
                CASE WHEN ISNULL(@ArenaCoinCount, 0) > 0 THEN CONCAT(' | Arena Coins: ', @ArenaCoinCount) ELSE '' END,
                CASE WHEN ISNULL(@VipPoints, 0) > 0 THEN CONCAT(' | VIP Points: ', @VipPoints) ELSE '' END
            );

            EXEC [VanGuard].dbo._ShardManagerSendLogOrChatMessage @RewardCharID, 0, @RewardMessage, 14403995;
        END;

        FETCH NEXT FROM reward_cursor INTO @PlaceNo, @RewardName, @ItemCodeName128, @ItemCount, @ArenaCoinCount, @VipPoints;
    END;

    CLOSE reward_cursor;
    DEALLOCATE reward_cursor;
END;
GO

IF OBJECT_ID('dbo._BrRumble_FinishEvent', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_FinishEvent;
GO

CREATE PROCEDURE dbo._BrRumble_FinishEvent
    @EventID uniqueidentifier = NULL,
    @RequestedBy varchar(64) = 'SQL',
    @Reason varchar(16) = 'WINNER'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @NoticeType tinyint = 3,
        @QueueDiscordOnFinish bit = 1,
        @EventCooldownMinutes int = 120,
        @WinnerCharID int,
        @WinnerCharName varchar(64),
        @RunnerUpCharID int,
        @RunnerUpCharName varchar(64),
        @ThirdCharID int,
        @ThirdCharName varchar(64),
        @Message varchar(512);

    IF @EventID IS NULL
    BEGIN
        SELECT TOP 1 @EventID = EventID
        FROM dbo._BrRumbleEvent
        WHERE Status = 'RUNNING'
        ORDER BY StartedAt DESC;
    END;

    IF @EventID IS NULL
        RETURN;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo._BrRumbleEvent
        WHERE EventID = @EventID
          AND Status = 'RUNNING'
    )
        RETURN;

    SELECT TOP 1
        @NoticeType = NoticeType,
        @QueueDiscordOnFinish = QueueDiscordOnFinish,
        @EventCooldownMinutes = EventCooldownMinutes
    FROM dbo._BrRumbleConfig
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    EXEC dbo._BrRumble_RecalcEventCounts @EventID = @EventID;

    SELECT TOP 1
        @WinnerCharID = CharID,
        @WinnerCharName = CharName
    FROM dbo._BrRumbleEntry
    WHERE EventID = @EventID
      AND EntryStatus = 'ACTIVE'
    ORDER BY KillCount DESC, QueuePosition ASC, CalledAt ASC;

    IF @WinnerCharID IS NULL
    BEGIN
        SELECT TOP 1
            @WinnerCharID = CharID,
            @WinnerCharName = CharName
        FROM dbo._BrRumbleEntry
        WHERE EventID = @EventID
        ORDER BY KillCount DESC, EliminatedAt DESC, QueuePosition ASC;
    END;

    UPDATE dbo._BrRumbleEntry
    SET Placement = NULL
    WHERE EventID = @EventID;

    IF @WinnerCharID IS NOT NULL
    BEGIN
        UPDATE dbo._BrRumbleEntry
        SET
            EntryStatus = CASE WHEN EntryStatus = 'ACTIVE' THEN 'WINNER' ELSE EntryStatus END,
            Placement = 1
        WHERE EventID = @EventID
          AND CharID = @WinnerCharID;
    END;

    ;WITH ranked_others AS (
        SELECT
            EntryID,
            ROW_NUMBER() OVER (
                ORDER BY
                    CASE WHEN EntryStatus = 'ACTIVE' THEN 0 ELSE 1 END,
                    ISNULL(EliminatedAt, CONVERT(datetime, '9999-12-31', 120)) DESC,
                    KillCount DESC,
                    QueuePosition ASC
            ) AS RankNo
        FROM dbo._BrRumbleEntry
        WHERE EventID = @EventID
          AND CharID <> ISNULL(@WinnerCharID, -1)
    )
    UPDATE e
    SET Placement = r.RankNo + 1
    FROM dbo._BrRumbleEntry e
    JOIN ranked_others r
        ON r.EntryID = e.EntryID;

    SELECT TOP 1
        @RunnerUpCharID = CharID,
        @RunnerUpCharName = CharName
    FROM dbo._BrRumbleEntry
    WHERE EventID = @EventID
      AND Placement = 2;

    SELECT TOP 1
        @ThirdCharID = CharID,
        @ThirdCharName = CharName
    FROM dbo._BrRumbleEntry
    WHERE EventID = @EventID
      AND Placement = 3;

    EXEC dbo._BrRumble_ApplyRewards @EventID = @EventID;

    DECLARE entrant_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT CharID
        FROM dbo._BrRumbleEntry
        WHERE EventID = @EventID
          AND EntryStatus IN ('ACTIVE', 'QUEUED', 'WINNER');

    DECLARE @CleanupCharID int;
    OPEN entrant_cursor;
    FETCH NEXT FROM entrant_cursor INTO @CleanupCharID;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        EXEC [VanGuard].dbo._ShardManagerEventSuit_Remove @CharID = @CleanupCharID;
        EXEC [VanGuard].dbo._ShardManagerTeleportPlayerToTown @CharID = @CleanupCharID;
        FETCH NEXT FROM entrant_cursor INTO @CleanupCharID;
    END;

    CLOSE entrant_cursor;
    DEALLOCATE entrant_cursor;

    UPDATE dbo._BrRumbleEvent
    SET
        Status = 'FINISHED',
        FinishedAt = GETDATE(),
        NextEntryAt = NULL,
        AliveCount = 0,
        WinnerCharID = @WinnerCharID,
        WinnerCharName = @WinnerCharName,
        RunnerUpCharID = @RunnerUpCharID,
        RunnerUpCharName = @RunnerUpCharName,
        ThirdCharID = @ThirdCharID,
        ThirdCharName = @ThirdCharName,
        Notes = LEFT(COALESCE(Notes + N' | ', N'') + N'Finished by ' + @RequestedBy + N' reason ' + @Reason, 1000)
    WHERE EventID = @EventID;

    UPDATE dbo._BrRumbleConfig
    SET
        RegistrationOpen = 0,
        LastEventFinishedAt = GETDATE(),
        NextAutoOpenAt = DATEADD(minute, ISNULL(@EventCooldownMinutes, 120), GETDATE()),
        UpdatedAt = GETDATE()
    WHERE ConfigID = (
        SELECT TOP 1 ConfigID
        FROM dbo._BrRumbleConfig
        ORDER BY UpdatedAt DESC, ConfigID DESC
    );

    SET @Message = CONCAT(
        '[BR] Winner: ',
        COALESCE(@WinnerCharName, 'N/A'),
        CASE WHEN @RunnerUpCharName IS NOT NULL THEN CONCAT(' | 2nd: ', @RunnerUpCharName) ELSE '' END,
        CASE WHEN @ThirdCharName IS NOT NULL THEN CONCAT(' | 3rd: ', @ThirdCharName) ELSE '' END
    );

    EXEC [VanGuard].dbo._ShardManagerSendNotice 0, @NoticeType, @Message;

    INSERT INTO dbo._BrRumbleLog (EventID, LogType, Severity, Details)
    VALUES (@EventID, 'FINISH', 'INFO', @Message);

    IF @QueueDiscordOnFinish = 1
        EXEC dbo._BrRumble_QueueDiscord
            @EventID = @EventID,
            @QueueType = 'FINISH',
            @Severity = 'INFO',
            @Title = 'Battle Royal finished',
            @Message = @Message;
END;
GO

IF OBJECT_ID('dbo._BrRumble_Tick', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_Tick;
GO

CREATE PROCEDURE dbo._BrRumble_Tick
    @RequestedBy varchar(64) = 'SQL'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @IsEnabled bit,
        @AutoStartEnabled bit,
        @MinOnlineToOpen int,
        @WindowStartHour tinyint,
        @WindowEndHour tinyint,
        @MaxEventDurationMinutes int,
        @NextAutoOpenAt datetime,
        @Now datetime = GETDATE(),
        @CurrentHour tinyint = DATEPART(hour, GETDATE()),
        @OnlinePlayers int = 0,
        @EventID uniqueidentifier,
        @Status varchar(16),
        @RegistrationClosesAt datetime,
        @StartedAt datetime,
        @NextEntryAt datetime,
        @AliveCount int = 0,
        @QueueCount int = 0,
        @Take int = 0;

    SELECT TOP 1
        @IsEnabled = IsEnabled,
        @AutoStartEnabled = AutoStartEnabled,
        @MinOnlineToOpen = MinOnlineToOpen,
        @WindowStartHour = WindowStartHour,
        @WindowEndHour = WindowEndHour,
        @MaxEventDurationMinutes = MaxEventDurationMinutes,
        @NextAutoOpenAt = NextAutoOpenAt
    FROM dbo._BrRumbleConfig
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    IF ISNULL(@IsEnabled, 0) = 0
        RETURN;

    SELECT @OnlinePlayers = COUNT(*)
    FROM [VanGuard].dbo._GameServerOnlinePlayerStatus WITH (NOLOCK)
    WHERE Status = 1;

    SELECT TOP 1
        @EventID = EventID,
        @Status = Status,
        @RegistrationClosesAt = RegistrationClosesAt,
        @StartedAt = StartedAt,
        @NextEntryAt = NextEntryAt,
        @AliveCount = AliveCount,
        @QueueCount = QueueCount
    FROM dbo._BrRumbleEvent
    WHERE Status IN ('REG_OPEN', 'RUNNING')
    ORDER BY OpenedAt DESC;

    IF @EventID IS NULL
    BEGIN
        IF ISNULL(@AutoStartEnabled, 0) = 0
            RETURN;

        IF NOT (
            (@WindowStartHour <= @WindowEndHour AND @CurrentHour BETWEEN @WindowStartHour AND @WindowEndHour)
            OR (@WindowStartHour > @WindowEndHour AND (@CurrentHour >= @WindowStartHour OR @CurrentHour <= @WindowEndHour))
        )
            RETURN;

        IF ISNULL(@OnlinePlayers, 0) < ISNULL(@MinOnlineToOpen, 20)
            RETURN;

        IF @NextAutoOpenAt IS NOT NULL AND @Now < @NextAutoOpenAt
            RETURN;

        EXEC dbo._BrRumble_OpenRegistration @RequestedBy = @RequestedBy;
        RETURN;
    END;

    IF @Status = 'REG_OPEN'
    BEGIN
        IF @Now >= @RegistrationClosesAt
            EXEC dbo._BrRumble_StartEvent @RequestedBy = @RequestedBy;

        RETURN;
    END;

    EXEC dbo._BrRumble_RecalcEventCounts @EventID = @EventID;

    SELECT TOP 1
        @AliveCount = AliveCount,
        @QueueCount = QueueCount,
        @NextEntryAt = NextEntryAt,
        @StartedAt = StartedAt
    FROM dbo._BrRumbleEvent
    WHERE EventID = @EventID;

    IF @StartedAt IS NOT NULL AND @Now > DATEADD(minute, ISNULL(@MaxEventDurationMinutes, 25), @StartedAt)
    BEGIN
        EXEC dbo._BrRumble_FinishEvent
            @EventID = @EventID,
            @RequestedBy = 'TIMEOUT',
            @Reason = 'TIMEOUT';
        RETURN;
    END;

    IF ISNULL(@QueueCount, 0) = 0 AND ISNULL(@AliveCount, 0) <= 1
    BEGIN
        EXEC dbo._BrRumble_FinishEvent
            @EventID = @EventID,
            @RequestedBy = 'AUTO_LAST_MAN',
            @Reason = 'WINNER';
        RETURN;
    END;

    IF ISNULL(@QueueCount, 0) > 0 AND @NextEntryAt IS NOT NULL AND @Now >= @NextEntryAt
    BEGIN
        SET @Take = CASE
            WHEN ISNULL(@AliveCount, 0) <= 0 AND @QueueCount >= 2 THEN 2
            WHEN ISNULL(@AliveCount, 0) <= 0 AND @QueueCount = 1 THEN 1
            ELSE 1
        END;

        EXEC dbo._BrRumble_CallQueuedEntrants
            @EventID = @EventID,
            @Take = @Take,
            @RequestedBy = 'TICK_ENTRY';
    END;
END;
GO

IF OBJECT_ID('dbo._BrRumble_ManualOpenRegistration', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_ManualOpenRegistration;
GO

CREATE PROCEDURE dbo._BrRumble_ManualOpenRegistration
    @RequestedBy varchar(64) = 'SQL_MANUAL'
AS
BEGIN
    SET NOCOUNT ON;

    EXEC dbo._BrRumble_OpenRegistration @RequestedBy = @RequestedBy;
END;
GO

IF OBJECT_ID('dbo._BrRumble_ManualStart', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_ManualStart;
GO

CREATE PROCEDURE dbo._BrRumble_ManualStart
    @RequestedBy varchar(64) = 'SQL_MANUAL'
AS
BEGIN
    SET NOCOUNT ON;

    EXEC dbo._BrRumble_StartEvent @RequestedBy = @RequestedBy;
END;
GO

IF OBJECT_ID('dbo._BrRumble_ManualFinish', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_ManualFinish;
GO

CREATE PROCEDURE dbo._BrRumble_ManualFinish
    @RequestedBy varchar(64) = 'SQL_MANUAL'
AS
BEGIN
    SET NOCOUNT ON;

    EXEC dbo._BrRumble_FinishEvent
        @RequestedBy = @RequestedBy,
        @Reason = 'MANUAL';
END;
GO

IF OBJECT_ID('dbo._BrRumble_Dashboard', 'P') IS NOT NULL
    DROP PROCEDURE dbo._BrRumble_Dashboard;
GO

CREATE PROCEDURE dbo._BrRumble_Dashboard
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1 *
    FROM dbo._BrRumbleConfig
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    SELECT TOP 1 *
    FROM dbo._BrRumbleEvent
    WHERE Status IN ('REG_OPEN', 'RUNNING')
    ORDER BY OpenedAt DESC;

    SELECT TOP 50 *
    FROM dbo._BrRumbleEntry
    WHERE EventID = (
        SELECT TOP 1 EventID
        FROM dbo._BrRumbleEvent
        ORDER BY OpenedAt DESC
    )
    ORDER BY
        CASE EntryStatus
            WHEN 'ACTIVE' THEN 0
            WHEN 'QUEUED' THEN 1
            WHEN 'REGISTERED' THEN 2
            WHEN 'WINNER' THEN 3
            ELSE 4
        END,
        ISNULL(QueuePosition, 999999),
        EntryID;

    SELECT TOP 50 *
    FROM dbo._BrRumbleLog
    ORDER BY LogID DESC;

    SELECT TOP 50 *
    FROM dbo._BrRumbleDiscordQueue
    ORDER BY QueueID DESC;
END;
GO
