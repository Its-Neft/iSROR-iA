USE [SILKROAD_R_SYSTEMS];
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('dbo._PveDynConfig', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._PveDynConfig (
        ConfigID int IDENTITY(1,1) PRIMARY KEY,
        IsEnabled bit NOT NULL CONSTRAINT DF__PveDynConfig_IsEnabled DEFAULT (1),
        MinOnlineToStart int NOT NULL CONSTRAINT DF__PveDynConfig_MinOnlineToStart DEFAULT (10),
        LowOnlineMax int NOT NULL CONSTRAINT DF__PveDynConfig_LowOnlineMax DEFAULT (40),
        MediumOnlineMax int NOT NULL CONSTRAINT DF__PveDynConfig_MediumOnlineMax DEFAULT (100),
        WindowStartHour tinyint NOT NULL CONSTRAINT DF__PveDynConfig_WindowStartHour DEFAULT (12),
        WindowEndHour tinyint NOT NULL CONSTRAINT DF__PveDynConfig_WindowEndHour DEFAULT (23),
        LowIntervalMinMinutes int NOT NULL CONSTRAINT DF__PveDynConfig_LowIntervalMinMinutes DEFAULT (60),
        LowIntervalMaxMinutes int NOT NULL CONSTRAINT DF__PveDynConfig_LowIntervalMaxMinutes DEFAULT (90),
        MediumIntervalMinMinutes int NOT NULL CONSTRAINT DF__PveDynConfig_MediumIntervalMinMinutes DEFAULT (35),
        MediumIntervalMaxMinutes int NOT NULL CONSTRAINT DF__PveDynConfig_MediumIntervalMaxMinutes DEFAULT (60),
        HighIntervalMinMinutes int NOT NULL CONSTRAINT DF__PveDynConfig_HighIntervalMinMinutes DEFAULT (20),
        HighIntervalMaxMinutes int NOT NULL CONSTRAINT DF__PveDynConfig_HighIntervalMaxMinutes DEFAULT (40),
        MaxEventDurationMinutes int NOT NULL CONSTRAINT DF__PveDynConfig_MaxEventDurationMinutes DEFAULT (25),
        NoticeType tinyint NOT NULL CONSTRAINT DF__PveDynConfig_NoticeType DEFAULT (3),
        QueueDiscordOnStart bit NOT NULL CONSTRAINT DF__PveDynConfig_QueueDiscordOnStart DEFAULT (1),
        QueueDiscordOnFinish bit NOT NULL CONSTRAINT DF__PveDynConfig_QueueDiscordOnFinish DEFAULT (1),
        QueueDiscordOnDeny bit NOT NULL CONSTRAINT DF__PveDynConfig_QueueDiscordOnDeny DEFAULT (1),
        NextEventRollAt datetime NULL,
        LastEventStartedAt datetime NULL,
        LastEventFinishedAt datetime NULL,
        UpdatedAt datetime NOT NULL CONSTRAINT DF__PveDynConfig_UpdatedAt DEFAULT (GETDATE()),
        Notes nvarchar(500) NULL
    );
END;
GO

IF OBJECT_ID('dbo._PveDynBossPool', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._PveDynBossPool (
        BossPoolID int IDENTITY(1,1) PRIMARY KEY,
        IsEnabled bit NOT NULL CONSTRAINT DF__PveDynBossPool_IsEnabled DEFAULT (1),
        RefObjID int NOT NULL,
        MonsterCodeName varchar(128) NOT NULL,
        DisplayName varchar(128) NOT NULL,
        MonsterKind varchar(16) NOT NULL CONSTRAINT DF__PveDynBossPool_MonsterKind DEFAULT ('UNIQUE'),
        ActivityBand varchar(16) NOT NULL CONSTRAINT DF__PveDynBossPool_ActivityBand DEFAULT ('ANY'),
        SpawnObjectType int NOT NULL CONSTRAINT DF__PveDynBossPool_SpawnObjectType DEFAULT (1),
        SpawnCount int NOT NULL CONSTRAINT DF__PveDynBossPool_SpawnCount DEFAULT (1),
        KillTarget int NOT NULL CONSTRAINT DF__PveDynBossPool_KillTarget DEFAULT (1),
        Weight int NOT NULL CONSTRAINT DF__PveDynBossPool_Weight DEFAULT (100),
        MinOnlinePlayers int NOT NULL CONSTRAINT DF__PveDynBossPool_MinOnlinePlayers DEFAULT (0),
        WorldID smallint NOT NULL CONSTRAINT DF__PveDynBossPool_WorldID DEFAULT (1),
        WorldLayerID smallint NOT NULL CONSTRAINT DF__PveDynBossPool_WorldLayerID DEFAULT (0),
        SpawnRadius float NOT NULL CONSTRAINT DF__PveDynBossPool_SpawnRadius DEFAULT (25),
        Notes nvarchar(500) NULL
    );

    CREATE INDEX IX__PveDynBossPool_Filter
        ON dbo._PveDynBossPool (IsEnabled, ActivityBand, MinOnlinePlayers, MonsterKind, Weight DESC);
END;
GO

IF OBJECT_ID('dbo._PveDynSpawnPoint', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._PveDynSpawnPoint (
        SpawnPointID int IDENTITY(1,1) PRIMARY KEY,
        IsEnabled bit NOT NULL CONSTRAINT DF__PveDynSpawnPoint_IsEnabled DEFAULT (1),
        PointName varchar(64) NOT NULL,
        RegionID smallint NOT NULL,
        PosX float NOT NULL,
        PosY float NOT NULL,
        PosZ float NOT NULL,
        WorldID smallint NOT NULL CONSTRAINT DF__PveDynSpawnPoint_WorldID DEFAULT (1),
        WorldLayerID smallint NOT NULL CONSTRAINT DF__PveDynSpawnPoint_WorldLayerID DEFAULT (0),
        ActivityBand varchar(16) NOT NULL CONSTRAINT DF__PveDynSpawnPoint_ActivityBand DEFAULT ('ANY'),
        Weight int NOT NULL CONSTRAINT DF__PveDynSpawnPoint_Weight DEFAULT (100),
        MinPlayers int NOT NULL CONSTRAINT DF__PveDynSpawnPoint_MinPlayers DEFAULT (0),
        Notes nvarchar(500) NULL
    );

    CREATE INDEX IX__PveDynSpawnPoint_Filter
        ON dbo._PveDynSpawnPoint (IsEnabled, ActivityBand, RegionID, MinPlayers, Weight DESC);
END;
GO

IF OBJECT_ID('dbo._PveDynActivitySnapshot', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._PveDynActivitySnapshot (
        SnapshotID bigint IDENTITY(1,1) PRIMARY KEY,
        SnapshotAt datetime NOT NULL CONSTRAINT DF__PveDynActivitySnapshot_SnapshotAt DEFAULT (GETDATE()),
        OnlinePlayers int NOT NULL,
        SafeZonePlayers int NOT NULL,
        JobPlayers int NOT NULL,
        TopRegionID int NULL,
        TopRegionPlayers int NULL
    );

    CREATE INDEX IX__PveDynActivitySnapshot_SnapshotAt
        ON dbo._PveDynActivitySnapshot (SnapshotAt DESC);
END;
GO

IF OBJECT_ID('dbo._PveDynActiveEvent', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._PveDynActiveEvent (
        EventID uniqueidentifier NOT NULL PRIMARY KEY,
        BossPoolID int NOT NULL,
        SpawnPointID int NOT NULL,
        Status varchar(16) NOT NULL,
        EventName varchar(128) NOT NULL,
        MonsterKind varchar(16) NOT NULL,
        RefObjID int NOT NULL,
        MonsterCodeName varchar(128) NOT NULL,
        EventKeyPrefix varchar(128) NOT NULL,
        StartedAt datetime NOT NULL,
        ExpiresAt datetime NOT NULL,
        FinishedAt datetime NULL,
        WorldID smallint NOT NULL,
        WorldLayerID smallint NOT NULL,
        RegionID smallint NOT NULL,
        PosX float NOT NULL,
        PosY float NOT NULL,
        PosZ float NOT NULL,
        SpawnCount int NOT NULL,
        KillTarget int NOT NULL,
        KillCount int NOT NULL CONSTRAINT DF__PveDynActiveEvent_KillCount DEFAULT (0),
        TriggerBand varchar(16) NOT NULL,
        TriggerOnlinePlayers int NOT NULL,
        TriggerTopRegionID int NULL,
        WinnerCharID int NULL,
        WinnerCharName varchar(64) NULL,
        Notes nvarchar(1000) NULL
    );

    CREATE INDEX IX__PveDynActiveEvent_Status
        ON dbo._PveDynActiveEvent (Status, StartedAt DESC);
END;
GO

IF OBJECT_ID('dbo._PveDynAttackLock', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._PveDynAttackLock (
        LockID bigint IDENTITY(1,1) PRIMARY KEY,
        EventID uniqueidentifier NOT NULL,
        HWID varchar(256) NOT NULL,
        PrimaryCharID int NOT NULL,
        PrimaryJID int NOT NULL,
        LastSeenAt datetime NOT NULL CONSTRAINT DF__PveDynAttackLock_LastSeenAt DEFAULT (GETDATE()),
        IsActive bit NOT NULL CONSTRAINT DF__PveDynAttackLock_IsActive DEFAULT (1)
    );

    CREATE INDEX IX__PveDynAttackLock_EventHwid
        ON dbo._PveDynAttackLock (EventID, HWID, IsActive);
END;
GO

IF OBJECT_ID('dbo._PveDynEventLog', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._PveDynEventLog (
        LogID bigint IDENTITY(1,1) PRIMARY KEY,
        EventID uniqueidentifier NULL,
        LogType varchar(32) NOT NULL,
        Severity varchar(16) NOT NULL,
        CharID int NULL,
        JID int NULL,
        CharName varchar(64) NULL,
        Details nvarchar(1000) NULL,
        CreatedAt datetime NOT NULL CONSTRAINT DF__PveDynEventLog_CreatedAt DEFAULT (GETDATE())
    );

    CREATE INDEX IX__PveDynEventLog_Event
        ON dbo._PveDynEventLog (EventID, LogType, CreatedAt DESC);
END;
GO

IF OBJECT_ID('dbo._PveDynDiscordQueue', 'U') IS NULL
BEGIN
    CREATE TABLE dbo._PveDynDiscordQueue (
        QueueID bigint IDENTITY(1,1) PRIMARY KEY,
        EventID uniqueidentifier NULL,
        QueueType varchar(32) NOT NULL,
        Severity varchar(16) NOT NULL,
        Title varchar(128) NOT NULL,
        Message nvarchar(1000) NOT NULL,
        Status varchar(16) NOT NULL CONSTRAINT DF__PveDynDiscordQueue_Status DEFAULT ('PENDING'),
        AttemptCount int NOT NULL CONSTRAINT DF__PveDynDiscordQueue_AttemptCount DEFAULT (0),
        LastAttemptAt datetime NULL,
        ProcessedAt datetime NULL,
        LastError nvarchar(1000) NULL,
        CreatedAt datetime NOT NULL CONSTRAINT DF__PveDynDiscordQueue_CreatedAt DEFAULT (GETDATE())
    );

    CREATE INDEX IX__PveDynDiscordQueue_Status
        ON dbo._PveDynDiscordQueue (Status, CreatedAt, QueueID);
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo._PveDynConfig)
BEGIN
    INSERT INTO dbo._PveDynConfig (Notes)
    VALUES (N'Dynamic PVE automation defaults.');
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo._PveDynBossPool)
BEGIN
    INSERT INTO dbo._PveDynBossPool (
        RefObjID,
        MonsterCodeName,
        DisplayName,
        MonsterKind,
        ActivityBand,
        SpawnObjectType,
        SpawnCount,
        KillTarget,
        Weight,
        MinOnlinePlayers,
        WorldID,
        WorldLayerID,
        SpawnRadius,
        Notes
    )
    SELECT TOP 8
        RefObjId,
        CodeName128,
        Name,
        'UNIQUE',
        CASE
            WHEN Lvl <= 40 THEN 'LOW'
            WHEN Lvl <= 90 THEN 'MEDIUM'
            ELSE 'HIGH'
        END,
        1,
        1,
        1,
        100,
        CASE
            WHEN Lvl <= 40 THEN 10
            WHEN Lvl <= 90 THEN 25
            ELSE 50
        END,
        ISNULL(WorldID, 1),
        0,
        20,
        N'Seeded from _RefUniqEvent'
    FROM dbo._RefUniqEvent
    WHERE RefObjId IS NOT NULL
      AND CodeName128 IS NOT NULL
    ORDER BY Lvl ASC, RefObjId ASC;

    INSERT INTO dbo._PveDynBossPool (
        RefObjID,
        MonsterCodeName,
        DisplayName,
        MonsterKind,
        ActivityBand,
        SpawnObjectType,
        SpawnCount,
        KillTarget,
        Weight,
        MinOnlinePlayers,
        WorldID,
        WorldLayerID,
        SpawnRadius,
        Notes
    )
    SELECT
        c.ID,
        c.CodeName128,
        c.CodeName128,
        'MONSTER',
        'HIGH',
        1,
        5,
        5,
        120,
        40,
        1,
        0,
        35,
        N'Seeded from event monster entries'
    FROM [SILKROAD_R_SHARD].dbo._RefObjCommon c
    WHERE c.CodeName128 IN ('MOB_EVENT_RM_ROC', 'MOB_EVENT_RM_BONEROC')
      AND NOT EXISTS (
            SELECT 1
            FROM dbo._PveDynBossPool b
            WHERE b.RefObjID = c.ID
      );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo._PveDynSpawnPoint)
BEGIN
    INSERT INTO dbo._PveDynSpawnPoint (
        PointName,
        RegionID,
        PosX,
        PosY,
        PosZ,
        WorldID,
        WorldLayerID,
        ActivityBand,
        Weight,
        MinPlayers,
        Notes
    )
    SELECT
        CONCAT('SeedPoint_', MonsterCodeName),
        RegionID,
        PosX,
        PosY,
        PosZ,
        1,
        0,
        'ANY',
        100,
        0,
        N'Seeded from _RefEventMonsterSpawn'
    FROM [SILKROAD_R_SHARD].dbo._RefEventMonsterSpawn
    WHERE Service = 0;
END;
GO
