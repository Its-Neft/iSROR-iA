USE [VanGuard];
GO

IF OBJECT_ID('[SILKROAD_R_SYSTEMS].dbo._PveDyn_Tick', 'P') IS NULL
    THROW 50100, 'Install pve_dynamic_event_schema.sql and pve_dynamic_event_procs.sql first.', 1;
GO

IF OBJECT_ID('dbo._GameServerControlMonsters', 'P') IS NOT NULL
    DROP PROCEDURE dbo._GameServerControlMonsters;
GO

CREATE PROCEDURE [dbo].[_GameServerControlMonsters]
    @CharID INT,
    @MonsterRefObjId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Allow bit = 1;

    EXEC [SILKROAD_R_SYSTEMS].dbo._PveDyn_ControlMonsterAttack
        @CharID = @CharID,
        @MonsterRefObjID = @MonsterRefObjId,
        @Allow = @Allow OUTPUT;

    IF @Allow = 1
        RETURN 1;

    RETURN 0;
END;
GO

IF OBJECT_ID('dbo._GameServerOnMonsterKilled', 'P') IS NOT NULL
    DROP PROCEDURE dbo._GameServerOnMonsterKilled;
GO

CREATE PROCEDURE [dbo].[_GameServerOnMonsterKilled]
    @CharID INT,
    @RegionID INT,
    @WorldID SMALLINT,
    @MonsterRefObjID INT,
    @LayerID SMALLINT,
    @Rarity TINYINT
AS
BEGIN
    SET NOCOUNT ON;

    EXEC [SILKROAD_R_SYSTEMS].dbo._PveDyn_OnMonsterKilled
        @CharID = @CharID,
        @MonsterRefObjID = @MonsterRefObjID;
END;
GO

/*
Hook strategy:
- Monster attack access is controlled in real time through _GameServerControlMonsters.
- Monster kills are tracked through _GameServerOnMonsterKilled.
- Unique kills are detected by polling SILKROAD_R_SHARD.dbo._CharUniqueKill inside _PveDyn_Tick.
*/
