USE [SILKROAD_R_SYSTEMS];
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('dbo._BrRumbleConfig', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._BrRumbleConfig (
        ConfigID int IDENTITY(1,1) PRIMARY KEY,
        IsEnabled bit NOT NULL CONSTRAINT DF__BrRumbleConfig_IsEnabled DEFAULT (1),
        AutoStartEnabled bit NOT NULL CONSTRAINT DF__BrRumbleConfig_AutoStartEnabled DEFAULT (0),
        RegistrationOpen bit NOT NULL CONSTRAINT DF__BrRumbleConfig_RegistrationOpen DEFAULT (0),
        MinOnlineToOpen int NOT NULL CONSTRAINT DF__BrRumbleConfig_MinOnlineToOpen DEFAULT (20),
        MinPlayersToStart int NOT NULL CONSTRAINT DF__BrRumbleConfig_MinPlayersToStart DEFAULT (6),
        MaxPlayers int NOT NULL CONSTRAINT DF__BrRumbleConfig_MaxPlayers DEFAULT (30),
        MinLevel int NOT NULL CONSTRAINT DF__BrRumbleConfig_MinLevel DEFAULT (90),
        RegistrationDurationMinutes int NOT NULL CONSTRAINT DF__BrRumbleConfig_RegistrationDurationMinutes DEFAULT (10),
        InitialEntrants int NOT NULL CONSTRAINT DF__BrRumbleConfig_InitialEntrants DEFAULT (2),
        EntryIntervalSeconds int NOT NULL CONSTRAINT DF__BrRumbleConfig_EntryIntervalSeconds DEFAULT (60),
        RefillDelaySeconds int NOT NULL CONSTRAINT DF__BrRumbleConfig_RefillDelaySeconds DEFAULT (10),
        MaxEventDurationMinutes int NOT NULL CONSTRAINT DF__BrRumbleConfig_MaxEventDurationMinutes DEFAULT (25),
        EventCooldownMinutes int NOT NULL CONSTRAINT DF__BrRumbleConfig_EventCooldownMinutes DEFAULT (120),
        WindowStartHour tinyint NOT NULL CONSTRAINT DF__BrRumbleConfig_WindowStartHour DEFAULT (18),
        WindowEndHour tinyint NOT NULL CONSTRAINT DF__BrRumbleConfig_WindowEndHour DEFAULT (23),
        NoticeType tinyint NOT NULL CONSTRAINT DF__BrRumbleConfig_NoticeType DEFAULT (3),
        RegistrationEventID int NOT NULL CONSTRAINT DF__BrRumbleConfig_RegistrationEventID DEFAULT (9001),
        QueueDiscordOnOpen bit NOT NULL CONSTRAINT DF__BrRumbleConfig_QueueDiscordOnOpen DEFAULT (1),
        QueueDiscordOnStart bit NOT NULL CONSTRAINT DF__BrRumbleConfig_QueueDiscordOnStart DEFAULT (1),
        QueueDiscordOnFinish bit NOT NULL CONSTRAINT DF__BrRumbleConfig_QueueDiscordOnFinish DEFAULT (1),
        QueueDiscordOnViolation bit NOT NULL CONSTRAINT DF__BrRumbleConfig_QueueDiscordOnViolation DEFAULT (1),
        ArenaWorldID smallint NOT NULL CONSTRAINT DF__BrRumbleConfig_ArenaWorldID DEFAULT (0),
        ArenaWorldLayerID smallint NOT NULL CONSTRAINT DF__BrRumbleConfig_ArenaWorldLayerID DEFAULT (0),
        ArenaRegionID smallint NOT NULL CONSTRAINT DF__BrRumbleConfig_ArenaRegionID DEFAULT (0),
        ArenaPos1X float NOT NULL CONSTRAINT DF__BrRumbleConfig_ArenaPos1X DEFAULT (0),
        ArenaPos1Y float NOT NULL CONSTRAINT DF__BrRumbleConfig_ArenaPos1Y DEFAULT (0),
        ArenaPos1Z float NOT NULL CONSTRAINT DF__BrRumbleConfig_ArenaPos1Z DEFAULT (0),
        ArenaPos2X float NOT NULL CONSTRAINT DF__BrRumbleConfig_ArenaPos2X DEFAULT (0),
        ArenaPos2Y float NOT NULL CONSTRAINT DF__BrRumbleConfig_ArenaPos2Y DEFAULT (0),
        ArenaPos2Z float NOT NULL CONSTRAINT DF__BrRumbleConfig_ArenaPos2Z DEFAULT (0),
        ArenaEntryX float NOT NULL CONSTRAINT DF__BrRumbleConfig_ArenaEntryX DEFAULT (0),
        ArenaEntryY float NOT NULL CONSTRAINT DF__BrRumbleConfig_ArenaEntryY DEFAULT (0),
        ArenaEntryZ float NOT NULL CONSTRAINT DF__BrRumbleConfig_ArenaEntryZ DEFAULT (0),
        NextAutoOpenAt datetime NULL,
        LastEventOpenedAt datetime NULL,
        LastEventStartedAt datetime NULL,
        LastEventFinishedAt datetime NULL,
        UpdatedAt datetime NOT NULL CONSTRAINT DF__BrRumbleConfig_UpdatedAt DEFAULT (GETDATE()),
        Notes nvarchar(500) NULL
    );
END;
GO

IF OBJECT_ID('dbo._BrRumbleRewardConfig', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._BrRumbleRewardConfig (
        RewardConfigID int IDENTITY(1,1) PRIMARY KEY,
        IsEnabled bit NOT NULL CONSTRAINT DF__BrRumbleRewardConfig_IsEnabled DEFAULT (1),
        PlaceNo int NOT NULL,
        RewardName varchar(64) NOT NULL,
        ItemCodeName128 varchar(128) NULL,
        ItemCount int NOT NULL CONSTRAINT DF__BrRumbleRewardConfig_ItemCount DEFAULT (0),
        ArenaCoinCount int NOT NULL CONSTRAINT DF__BrRumbleRewardConfig_ArenaCoinCount DEFAULT (0),
        VipPoints int NOT NULL CONSTRAINT DF__BrRumbleRewardConfig_VipPoints DEFAULT (0),
        Notes nvarchar(500) NULL
    );

    CREATE UNIQUE INDEX UX__BrRumbleRewardConfig_Place
        ON dbo._BrRumbleRewardConfig (PlaceNo);
END;
GO

IF OBJECT_ID('dbo._BrRumbleEvent', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._BrRumbleEvent (
        EventID uniqueidentifier NOT NULL PRIMARY KEY,
        EventName varchar(128) NOT NULL,
        Status varchar(16) NOT NULL,
        OpenedAt datetime NOT NULL,
        RegistrationClosesAt datetime NOT NULL,
        StartedAt datetime NULL,
        FinishedAt datetime NULL,
        NextEntryAt datetime NULL,
        RegisteredCount int NOT NULL CONSTRAINT DF__BrRumbleEvent_RegisteredCount DEFAULT (0),
        AliveCount int NOT NULL CONSTRAINT DF__BrRumbleEvent_AliveCount DEFAULT (0),
        CalledCount int NOT NULL CONSTRAINT DF__BrRumbleEvent_CalledCount DEFAULT (0),
        QueueCount int NOT NULL CONSTRAINT DF__BrRumbleEvent_QueueCount DEFAULT (0),
        WinnerCharID int NULL,
        WinnerCharName varchar(64) NULL,
        RunnerUpCharID int NULL,
        RunnerUpCharName varchar(64) NULL,
        ThirdCharID int NULL,
        ThirdCharName varchar(64) NULL,
        RequestedBy varchar(64) NOT NULL,
        Notes nvarchar(1000) NULL
    );

    CREATE INDEX IX__BrRumbleEvent_Status
        ON dbo._BrRumbleEvent (Status, OpenedAt DESC);
END;
GO

IF OBJECT_ID('dbo._BrRumbleEntry', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._BrRumbleEntry (
        EntryID bigint IDENTITY(1,1) PRIMARY KEY,
        EventID uniqueidentifier NOT NULL,
        CharID int NOT NULL,
        JID int NULL,
        CharName varchar(64) NOT NULL,
        HWID varchar(256) NULL,
        IPAddress varchar(64) NULL,
        QueuePosition int NULL,
        EntryStatus varchar(16) NOT NULL,
        RegisteredAt datetime NOT NULL CONSTRAINT DF__BrRumbleEntry_RegisteredAt DEFAULT (GETDATE()),
        CalledAt datetime NULL,
        EliminatedAt datetime NULL,
        EliminatedByCharID int NULL,
        EliminatedByCharName varchar(64) NULL,
        Placement int NULL,
        KillCount int NOT NULL CONSTRAINT DF__BrRumbleEntry_KillCount DEFAULT (0),
        Notes nvarchar(1000) NULL
    );

    CREATE INDEX IX__BrRumbleEntry_EventStatus
        ON dbo._BrRumbleEntry (EventID, EntryStatus, QueuePosition, RegisteredAt);

    CREATE INDEX IX__BrRumbleEntry_Char
        ON dbo._BrRumbleEntry (CharID, EventID, EntryStatus);
END;
GO

IF OBJECT_ID('dbo._BrRumbleLog', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._BrRumbleLog (
        LogID bigint IDENTITY(1,1) PRIMARY KEY,
        EventID uniqueidentifier NULL,
        CharID int NULL,
        JID int NULL,
        CharName varchar(64) NULL,
        LogType varchar(32) NOT NULL,
        Severity varchar(16) NOT NULL,
        Details nvarchar(1000) NULL,
        CreatedAt datetime NOT NULL CONSTRAINT DF__BrRumbleLog_CreatedAt DEFAULT (GETDATE())
    );

    CREATE INDEX IX__BrRumbleLog_Event
        ON dbo._BrRumbleLog (EventID, LogType, CreatedAt DESC);
END;
GO

IF OBJECT_ID('dbo._BrRumbleDiscordQueue', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._BrRumbleDiscordQueue (
        QueueID bigint IDENTITY(1,1) PRIMARY KEY,
        EventID uniqueidentifier NULL,
        QueueType varchar(32) NOT NULL,
        Severity varchar(16) NOT NULL,
        Title varchar(128) NOT NULL,
        Message nvarchar(1000) NOT NULL,
        Status varchar(16) NOT NULL CONSTRAINT DF__BrRumbleDiscordQueue_Status DEFAULT ('PENDING'),
        AttemptCount int NOT NULL CONSTRAINT DF__BrRumbleDiscordQueue_AttemptCount DEFAULT (0),
        LastAttemptAt datetime NULL,
        ProcessedAt datetime NULL,
        LastError nvarchar(1000) NULL,
        CreatedAt datetime NOT NULL CONSTRAINT DF__BrRumbleDiscordQueue_CreatedAt DEFAULT (GETDATE())
    );

    CREATE INDEX IX__BrRumbleDiscordQueue_Status
        ON dbo._BrRumbleDiscordQueue (Status, CreatedAt, QueueID);
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo._BrRumbleConfig)
BEGIN
    INSERT INTO dbo._BrRumbleConfig (Notes)
    VALUES (N'Battle Royal Rumble defaults. Configure arena coordinates before enabling auto start.');
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo._BrRumbleRewardConfig)
BEGIN
    INSERT INTO dbo._BrRumbleRewardConfig (
        PlaceNo,
        RewardName,
        ItemCodeName128,
        ItemCount,
        ArenaCoinCount,
        VipPoints,
        Notes
    )
    VALUES
        (1, 'Champion', NULL, 0, 10, 15, N'Winner reward'),
        (2, 'Runner-up', NULL, 0, 6, 8, N'Second place reward'),
        (3, 'Third place', NULL, 0, 3, 4, N'Third place reward');
END;
GO
