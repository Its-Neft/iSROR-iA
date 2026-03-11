USE [VanGuard];
GO

IF OBJECT_ID('[SILKROAD_R_SYSTEMS].dbo._BrRumble_Tick', 'P') IS NULL
    THROW 50200, 'Install battle_royal_event_schema.sql and battle_royal_event_procs.sql first.', 1;
GO

IF OBJECT_ID('dbo._GameServerOnRegisterEvent', 'P') IS NOT NULL
    DROP PROCEDURE dbo._GameServerOnRegisterEvent;
GO

CREATE PROCEDURE [dbo].[_GameServerOnRegisterEvent]
    @EventID INT,
    @CharID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @RegistrationEventID int;
    DECLARE @Result int = 0;

    SELECT TOP 1 @RegistrationEventID = RegistrationEventID
    FROM [SILKROAD_R_SYSTEMS].dbo._BrRumbleConfig
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    IF @EventID = @RegistrationEventID
    BEGIN
        EXEC @Result = [SILKROAD_R_SYSTEMS].dbo._BrRumble_RegisterToggle
            @CharID = @CharID,
            @RequestedBy = 'HOOK_EVENT_REGISTER';
        RETURN @Result;
    END;

    IF EXISTS (
        SELECT 1
        FROM _GameServerEventScheduling_Register_Participants WITH (NOLOCK)
        WHERE CharID LIKE @CharID
          AND EventID LIKE @EventID
    )
    BEGIN
        DELETE FROM _GameServerEventScheduling_Register_Participants
        WHERE CharID LIKE @CharID
          AND EventID LIKE @EventID;

        RETURN 0;
    END
    ELSE
    BEGIN
        INSERT INTO _GameServerEventScheduling_Register_Participants
        VALUES (@EventID, @CharID);

        RETURN 1;
    END;
END;
GO

IF OBJECT_ID('dbo._GameServerIsUserRegisteredAtEvent', 'P') IS NOT NULL
    DROP PROCEDURE dbo._GameServerIsUserRegisteredAtEvent;
GO

CREATE PROCEDURE [dbo].[_GameServerIsUserRegisteredAtEvent]
    @EventID INT,
    @CharID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @RegistrationEventID int;
    DECLARE @Result int = 0;

    SELECT TOP 1 @RegistrationEventID = RegistrationEventID
    FROM [SILKROAD_R_SYSTEMS].dbo._BrRumbleConfig
    ORDER BY UpdatedAt DESC, ConfigID DESC;

    IF @EventID = @RegistrationEventID
    BEGIN
        EXEC @Result = [SILKROAD_R_SYSTEMS].dbo._BrRumble_IsRegistered @CharID = @CharID;
        RETURN @Result;
    END;

    IF EXISTS (
        SELECT 1
        FROM _GameServerEventScheduling_Register_Participants WITH (NOLOCK)
        WHERE CharID LIKE @CharID
          AND EventID LIKE @EventID
    )
        RETURN 1;

    RETURN 0;
END;
GO

IF OBJECT_ID('dbo._GameServerOnKill', 'P') IS NOT NULL
    DROP PROCEDURE dbo._GameServerOnKill;
GO

CREATE PROCEDURE [dbo].[_GameServerOnKill]
    @KillerCharID INT,
    @KilledCharID INT,
    @RegionID INT,
    @WorldID SMALLINT,
    @IsInJobMode BIT,
    @LayerID SMALLINT
AS
BEGIN
    SET NOCOUNT ON;

    EXEC [SILKROAD_R_SYSTEMS].dbo._BrRumble_ProcessKill
        @KillerCharID = @KillerCharID,
        @KilledCharID = @KilledCharID,
        @RegionID = @RegionID,
        @WorldID = @WorldID;
END;
GO

IF OBJECT_ID('dbo._GameServerOnPlayerDie', 'P') IS NOT NULL
    DROP PROCEDURE dbo._GameServerOnPlayerDie;
GO

CREATE PROCEDURE [dbo].[_GameServerOnPlayerDie]
    @CharID INT,
    @WorldID SMALLINT,
    @LayerID SMALLINT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO _GUICommands ([Type], Data1)
    VALUES (10, @CharID);

    EXEC [SILKROAD_R_SYSTEMS].dbo._BrRumble_ProcessDeath
        @CharID = @CharID,
        @WorldID = @WorldID,
        @LayerID = @LayerID;
END;
GO

IF OBJECT_ID('dbo._GameServerControlTeleport', 'P') IS NOT NULL
    DROP PROCEDURE dbo._GameServerControlTeleport;
GO

CREATE PROCEDURE [dbo].[_GameServerControlTeleport]
    @CharID INT,
    @TargetID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Allow bit = 1;
    DECLARE @WorldID INT;
    DECLARE @RegionID INT;

    EXEC [SILKROAD_R_SYSTEMS].dbo._RefControlTeleport @CharID, @TargetID;

    IF @CharID >= 0
    BEGIN
        SELECT
            @WorldID = WorldID,
            @RegionID = Region
        FROM [VanGuard].[dbo].[_GameServerOnlinePlayerStatus] WITH (NOLOCK)
        WHERE CharID = @CharID;

        IF @WorldID IS NOT NULL AND @RegionID IS NOT NULL
        BEGIN
            EXEC [SILKROAD_R_SYSTEMS].[dbo].[_Pet_Disable_Region_WorldID_ByCharID]
                @CharID,
                @WorldID,
                @RegionID;
        END;
    END;

    EXEC [SILKROAD_R_SYSTEMS].dbo._BrRumble_ControlTeleport
        @CharID = @CharID,
        @Allow = @Allow OUTPUT;

    IF @Allow = 0
        RETURN 0;

    RETURN 1;
END;
GO

IF OBJECT_ID('dbo._ShardManagerOnPlayerDisconnect', 'P') IS NOT NULL
    DROP PROCEDURE dbo._ShardManagerOnPlayerDisconnect;
GO

CREATE PROCEDURE [dbo].[_ShardManagerOnPlayerDisconnect]
    @CharID INT
AS
BEGIN
    DECLARE @Key VARCHAR(32);
    DECLARE @Characters VARCHAR(36) = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    DECLARE @Counter INT = 1;
    DECLARE @RandomPosition INT;

    SET @Key = '';

    WHILE @Counter <= 32
    BEGIN
        SET @RandomPosition = CAST((RAND() * 36) AS INT) + 1;
        SET @Key = @Key + SUBSTRING(@Characters, @RandomPosition, 1);
        SET @Counter = @Counter + 1;
    END;

    UPDATE VanGuard.dbo._GameServerWebAppsKeys
    SET [Key] = @Key
    WHERE CharID = @CharID;

    UPDATE _GameServerOnlinePlayerStatus
    SET [Status] = 0,
        IsInExchangeState = 0
    WHERE CharID = @CharID;

    DECLARE @CharName VARCHAR(22) = (
        SELECT CharName16
        FROM SILKROAD_R_SHARD.dbo._Char
        WHERE CharID = @CharID
    );

    IF EXISTS (
        SELECT 1
        FROM VanGuard.dbo._GameServerMatching_Register_Participants
        WHERE CharName = @CharName
    )
    BEGIN
        DELETE FROM _GameServerMatching_Register_Participants
        WHERE CharName = @CharName;
    END;

    EXEC [SILKROAD_R_SYSTEMS].dbo._BrRumble_ProcessDisconnect @CharID = @CharID;

    INSERT INTO _GUICommands ([Type], Data1)
    VALUES (2, @CharID);

    SELECT 1;
END;
GO

/*
Battle Royal hook map
- _GameServerOnRegisterEvent: optional registration through EventID
- _GameServerIsUserRegisteredAtEvent: optional UI state check
- _GameServerOnKill: elimination by PvP kill
- _GameServerOnPlayerDie: fallback elimination on death
- _GameServerControlTeleport: blocks escape while queued or active
- _ShardManagerOnPlayerDisconnect: handles forfeits and queue cleanup
*/
