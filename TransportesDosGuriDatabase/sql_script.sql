IF DB_ID(N'TransportesDosGuriDB') IS NULL
BEGIN
    CREATE DATABASE [TransportesDosGuriDB];
END;
GO

USE [TransportesDosGuriDB];
GO

IF OBJECT_ID(N'dbo.AspNetUsers', N'U') IS NOT NULL
    THROW 51000, 'TransportesDosGuriDB já contém o schema. Este arquivo é para criação inicial, não para reexecução/migração.', 1;
GO



/*
===========================================================
ASP.NET IDENTITY - USUÁRIOS
===========================================================
*/

CREATE TABLE [dbo].[AspNetUsers]
(
    [Id] BIGINT IDENTITY(1,1) NOT NULL,

    [UserName] NVARCHAR(256) NULL,
    [NormalizedUserName] NVARCHAR(256) NULL,

    [Email] NVARCHAR(256) NULL,
    [NormalizedEmail] NVARCHAR(256) NULL,

    [EmailConfirmed] BIT NOT NULL
        CONSTRAINT [DF_AspNetUsers_EmailConfirmed]
        DEFAULT 0,

    [PasswordHash] NVARCHAR(MAX) NULL,

    [SecurityStamp] NVARCHAR(MAX) NULL,
    [ConcurrencyStamp] NVARCHAR(MAX) NULL,

    [PhoneNumber] NVARCHAR(MAX) NULL,

    [PhoneNumberConfirmed] BIT NOT NULL
        CONSTRAINT [DF_AspNetUsers_PhoneNumberConfirmed]
        DEFAULT 0,

    [TwoFactorEnabled] BIT NOT NULL
        CONSTRAINT [DF_AspNetUsers_TwoFactorEnabled]
        DEFAULT 0,

    [LockoutEnd] DATETIMEOFFSET NULL,

    [LockoutEnabled] BIT NOT NULL
        CONSTRAINT [DF_AspNetUsers_LockoutEnabled]
        DEFAULT 0,

    [AccessFailedCount] INT NOT NULL
        CONSTRAINT [DF_AspNetUsers_AccessFailedCount]
        DEFAULT 0,

    [Name] NVARCHAR(100) NULL,
    [LastName] NVARCHAR(100) NULL,
    [IdentityNumber] NVARCHAR(50) NULL,
    [ZipCode] NVARCHAR(20) NULL,
    [Address] NVARCHAR(256) NULL,

    [AddressNumber] INT NOT NULL
        CONSTRAINT [DF_AspNetUsers_AddressNumber]
        DEFAULT 0,

    [District] NVARCHAR(100) NULL,
    [City] NVARCHAR(100) NULL,
    [State] NVARCHAR(50) NULL,

    [CustomerAsaasId] NVARCHAR(100) NULL,

    [RefreshToken] NVARCHAR(MAX) NULL,
    [RefreshTokenExpirationDateTime] DATETIME2 NULL,

    CONSTRAINT [PK_AspNetUsers]
        PRIMARY KEY CLUSTERED ([Id] ASC)
);
GO



/*
===========================================================
ASP.NET IDENTITY - ROLES
===========================================================
*/

CREATE TABLE [dbo].[AspNetRoles]
(
    [Id] BIGINT IDENTITY(1,1) NOT NULL,

    [Name] NVARCHAR(256) NULL,
    [NormalizedName] NVARCHAR(256) NULL,
    [ConcurrencyStamp] NVARCHAR(MAX) NULL,

    CONSTRAINT [PK_AspNetRoles]
        PRIMARY KEY CLUSTERED ([Id] ASC)
);
GO



/*
===========================================================
ASP.NET IDENTITY - USER ROLES
===========================================================
*/

CREATE TABLE [dbo].[AspNetUserRoles]
(
    [UserId] BIGINT NOT NULL,
    [RoleId] BIGINT NOT NULL,

    CONSTRAINT [PK_AspNetUserRoles]
        PRIMARY KEY CLUSTERED
        (
            [UserId],
            [RoleId]
        ),

    CONSTRAINT [FK_AspNetUserRoles_AspNetUsers]
        FOREIGN KEY ([UserId])
        REFERENCES [dbo].[AspNetUsers] ([Id])
        ON DELETE CASCADE,

    CONSTRAINT [FK_AspNetUserRoles_AspNetRoles]
        FOREIGN KEY ([RoleId])
        REFERENCES [dbo].[AspNetRoles] ([Id])
        ON DELETE CASCADE
);
GO



/*
===========================================================
ASP.NET IDENTITY - USER CLAIMS
===========================================================
*/

CREATE TABLE [dbo].[AspNetUserClaims]
(
    [Id] INT IDENTITY(1,1) NOT NULL,
    [UserId] BIGINT NOT NULL,
    [ClaimType] NVARCHAR(MAX) NULL,
    [ClaimValue] NVARCHAR(MAX) NULL,

    CONSTRAINT [PK_AspNetUserClaims]
        PRIMARY KEY CLUSTERED ([Id]),

    CONSTRAINT [FK_AspNetUserClaims_AspNetUsers]
        FOREIGN KEY ([UserId])
        REFERENCES [dbo].[AspNetUsers] ([Id])
        ON DELETE CASCADE
);
GO



/*
===========================================================
ASP.NET IDENTITY - ROLE CLAIMS
===========================================================
*/

CREATE TABLE [dbo].[AspNetRoleClaims]
(
    [Id] INT IDENTITY(1,1) NOT NULL,
    [RoleId] BIGINT NOT NULL,
    [ClaimType] NVARCHAR(MAX) NULL,
    [ClaimValue] NVARCHAR(MAX) NULL,

    CONSTRAINT [PK_AspNetRoleClaims]
        PRIMARY KEY CLUSTERED ([Id]),

    CONSTRAINT [FK_AspNetRoleClaims_AspNetRoles]
        FOREIGN KEY ([RoleId])
        REFERENCES [dbo].[AspNetRoles] ([Id])
        ON DELETE CASCADE
);
GO



/*
===========================================================
ASP.NET IDENTITY - EXTERNAL LOGINS
===========================================================
*/

CREATE TABLE [dbo].[AspNetUserLogins]
(
    [LoginProvider] NVARCHAR(128) NOT NULL,
    [ProviderKey] NVARCHAR(128) NOT NULL,
    [ProviderDisplayName] NVARCHAR(MAX) NULL,
    [UserId] BIGINT NOT NULL,

    CONSTRAINT [PK_AspNetUserLogins]
        PRIMARY KEY CLUSTERED
        (
            [LoginProvider],
            [ProviderKey]
        ),

    CONSTRAINT [FK_AspNetUserLogins_AspNetUsers]
        FOREIGN KEY ([UserId])
        REFERENCES [dbo].[AspNetUsers] ([Id])
        ON DELETE CASCADE
);
GO



/*
===========================================================
ASP.NET IDENTITY - USER TOKENS
===========================================================
*/

CREATE TABLE [dbo].[AspNetUserTokens]
(
    [UserId] BIGINT NOT NULL,
    [LoginProvider] NVARCHAR(128) NOT NULL,
    [Name] NVARCHAR(128) NOT NULL,
    [Value] NVARCHAR(MAX) NULL,

    CONSTRAINT [PK_AspNetUserTokens]
        PRIMARY KEY CLUSTERED
        (
            [UserId],
            [LoginProvider],
            [Name]
        ),

    CONSTRAINT [FK_AspNetUserTokens_AspNetUsers]
        FOREIGN KEY ([UserId])
        REFERENCES [dbo].[AspNetUsers] ([Id])
        ON DELETE CASCADE
);
GO



/*
===========================================================
AIRCRAFT
===========================================================
*/

CREATE TABLE [dbo].[Aircraft]
(
    [Id] BIGINT IDENTITY(1,1) NOT NULL,
    [Type] INT NOT NULL,
    [Model] NVARCHAR(100) NULL,

    CONSTRAINT [PK_Aircraft]
        PRIMARY KEY CLUSTERED ([Id] ASC)
);
GO



/*
===========================================================
AIRPORT
===========================================================
*/

CREATE TABLE [dbo].[Airport]
(
    [Id] BIGINT IDENTITY(1,1) NOT NULL,
    [Name] NVARCHAR(200) NULL,
    [City] NVARCHAR(100) NULL,
    [State] NVARCHAR(100) NULL,
    [Country] NVARCHAR(100) NULL,

    CONSTRAINT [PK_Airport]
        PRIMARY KEY CLUSTERED ([Id] ASC)
);
GO



/*
===========================================================
ASAAS INTEGRATION
===========================================================
*/

CREATE TABLE [dbo].[AsaasIntegration]
(
    [Id] BIGINT IDENTITY(1,1) NOT NULL,
    [Environment] NVARCHAR(50) NULL,
    [ApiKey] NVARCHAR(255) NULL,
    [BaseUrl] NVARCHAR(255) NULL,

    [IsActive] BIT NOT NULL
        CONSTRAINT [DF_AsaasIntegration_IsActive]
        DEFAULT 0,

    CONSTRAINT [PK_AsaasIntegration]
        PRIMARY KEY CLUSTERED ([Id] ASC)
);
GO



/*
===========================================================
TRIP
===========================================================
*/

CREATE TABLE [dbo].[Trip]
(
    [Id] BIGINT IDENTITY(1,1) NOT NULL,
    [TripName] NVARCHAR(150) NULL,
    [OriginAirportId] BIGINT NOT NULL,
    [DestinyAirportId] BIGINT NOT NULL,
    [DepartureTime] DATETIME2 NOT NULL,
    [ArrivalTime] DATETIME2 NOT NULL,
    [TotalPrice] DECIMAL(18, 2) NOT NULL,

    CONSTRAINT [PK_Trip]
        PRIMARY KEY CLUSTERED ([Id] ASC),

    CONSTRAINT [FK_Trip_OriginAirport]
        FOREIGN KEY ([OriginAirportId])
        REFERENCES [dbo].[Airport] ([Id]),

    CONSTRAINT [FK_Trip_DestinyAirport]
        FOREIGN KEY ([DestinyAirportId])
        REFERENCES [dbo].[Airport] ([Id])
);
GO



/*
===========================================================
FLIGHT
===========================================================
*/

CREATE TABLE [dbo].[Flight]
(
    [Id] BIGINT IDENTITY(1,1) NOT NULL,
    [AircraftId] BIGINT NOT NULL,
    [OriginAirportId] BIGINT NOT NULL,
    [DestinyAirportId] BIGINT NOT NULL,
    [DepartureTime] DATETIME2 NOT NULL,
    [ArrivalTime] DATETIME2 NOT NULL,
    [BasePrice] DECIMAL(18, 2) NOT NULL,
    [TripId] BIGINT NOT NULL,

    CONSTRAINT [PK_Flight]
        PRIMARY KEY CLUSTERED ([Id] ASC),

    CONSTRAINT [FK_Flight_Aircraft]
        FOREIGN KEY ([AircraftId])
        REFERENCES [dbo].[Aircraft] ([Id]),

    CONSTRAINT [FK_Flight_OriginAirport]
        FOREIGN KEY ([OriginAirportId])
        REFERENCES [dbo].[Airport] ([Id]),

    CONSTRAINT [FK_Flight_DestinyAirport]
        FOREIGN KEY ([DestinyAirportId])
        REFERENCES [dbo].[Airport] ([Id]),

    CONSTRAINT [FK_Flight_Trip]
        FOREIGN KEY ([TripId])
        REFERENCES [dbo].[Trip] ([Id])
);
GO



/*
===========================================================
SEAT
===========================================================
*/

CREATE TABLE [dbo].[Seat]
(
    [Id] BIGINT IDENTITY(1,1) NOT NULL,
    [AircraftId] BIGINT NOT NULL,
    [SeatNumber] NVARCHAR(10) NULL,
    [Class] INT NOT NULL,
    [Location] INT NOT NULL,
    [Side] INT NOT NULL,

    CONSTRAINT [PK_Seat]
        PRIMARY KEY CLUSTERED ([Id] ASC),

    CONSTRAINT [FK_Seat_Aircraft]
        FOREIGN KEY ([AircraftId])
        REFERENCES [dbo].[Aircraft] ([Id])
);
GO



/*
===========================================================
FLIGHT SEAT
===========================================================
*/

CREATE TABLE [dbo].[FlightSeat]
(
    [Id] BIGINT IDENTITY(1,1) NOT NULL,
    [FlightId] BIGINT NOT NULL,
    [AircraftId] BIGINT NOT NULL,
    [SeatNumber] NVARCHAR(10) NULL,
    [Class] INT NOT NULL,
    [Location] INT NOT NULL,
    [Side] INT NOT NULL,

    [Status] INT NOT NULL
        CONSTRAINT [DF_FlightSeat_Status]
        DEFAULT 0,

    CONSTRAINT [PK_FlightSeat]
        PRIMARY KEY CLUSTERED ([Id] ASC),

    CONSTRAINT [FK_FlightSeat_Flight]
        FOREIGN KEY ([FlightId])
        REFERENCES [dbo].[Flight] ([Id]),

    CONSTRAINT [FK_FlightSeat_Aircraft]
        FOREIGN KEY ([AircraftId])
        REFERENCES [dbo].[Aircraft] ([Id])
);
GO



/*
===========================================================
SCHEDULE
===========================================================
*/

CREATE TABLE [dbo].[Schedule]
(
    [Id] BIGINT IDENTITY(1,1) NOT NULL,
    [FlightId] BIGINT NOT NULL,
    [AirportId] BIGINT NOT NULL,
    [DepartureTime] DATETIME2 NOT NULL,
    [ArrivalTime] DATETIME2 NOT NULL,

    CONSTRAINT [PK_Schedule]
        PRIMARY KEY CLUSTERED ([Id] ASC),

    CONSTRAINT [FK_Schedule_Flight]
        FOREIGN KEY ([FlightId])
        REFERENCES [dbo].[Flight] ([Id]),

    CONSTRAINT [FK_Schedule_Airport]
        FOREIGN KEY ([AirportId])
        REFERENCES [dbo].[Airport] ([Id])
);
GO



/*
===========================================================
PURCHASE
===========================================================
*/

CREATE TABLE [dbo].[Purchase]
(
    [Id] BIGINT IDENTITY(1,1) NOT NULL,
    [ApplicationUserId] BIGINT NOT NULL,
    [TripId] BIGINT NOT NULL,
    [PurchaseDate] DATETIME2 NOT NULL,
    [PurchasePrice] DECIMAL(18, 2) NOT NULL,

    [Status] INT NOT NULL
        CONSTRAINT [DF_Purchase_Status]
        DEFAULT 0,

    -- Integração Asaas
    [AsaasPaymentId] NVARCHAR(100) NULL,
    [AsaasInvoiceUrl] NVARCHAR(500) NULL,

    CONSTRAINT [PK_Purchase]
        PRIMARY KEY CLUSTERED ([Id] ASC),

    CONSTRAINT [FK_Purchase_AspNetUsers]
        FOREIGN KEY ([ApplicationUserId])
        REFERENCES [dbo].[AspNetUsers] ([Id])
        ON DELETE CASCADE,

    CONSTRAINT [FK_Purchase_Trip]
        FOREIGN KEY ([TripId])
        REFERENCES [dbo].[Trip] ([Id])
);
GO



CREATE TABLE [dbo].[Reservation]
(
    [Id] BIGINT IDENTITY(1,1) NOT NULL,
    [ApplicationUserId] BIGINT NOT NULL,
    [FlightSeatId] BIGINT NOT NULL,
    [PurchaseId] BIGINT NOT NULL,
    [ReservationDate] DATETIME2 NOT NULL,

    [Status] INT NOT NULL
        CONSTRAINT [DF_Reservation_Status]
        DEFAULT 0,

    [Price] DECIMAL(18, 2) NOT NULL,

    CONSTRAINT [PK_Reservation]
        PRIMARY KEY CLUSTERED ([Id] ASC),

    CONSTRAINT [FK_Reservation_AspNetUsers]
        FOREIGN KEY ([ApplicationUserId])
        REFERENCES [dbo].[AspNetUsers] ([Id]),

    CONSTRAINT [FK_Reservation_FlightSeat]
        FOREIGN KEY ([FlightSeatId])
        REFERENCES [dbo].[FlightSeat] ([Id]),

    CONSTRAINT [FK_Reservation_Purchase]
        FOREIGN KEY ([PurchaseId])
        REFERENCES [dbo].[Purchase] ([Id])
        ON DELETE CASCADE
);
GO



/*
===========================================================
USER REQUEST
===========================================================
*/

CREATE TABLE [dbo].[UserRequest]
(
    [Id] BIGINT IDENTITY(1,1) NOT NULL,
    [Price] DECIMAL(18, 2) NOT NULL,
    [DueDate] DATE NOT NULL,
    [ApplicationUserId] BIGINT NOT NULL,
    [AsaasSubscriptionId] NVARCHAR(100) NULL,

    CONSTRAINT [PK_UserRequest]
        PRIMARY KEY CLUSTERED ([Id] ASC),

    CONSTRAINT [FK_UserRequest_AspNetUsers]
        FOREIGN KEY ([ApplicationUserId])
        REFERENCES [dbo].[AspNetUsers] ([Id])
        ON DELETE CASCADE
);
GO


/* ASP.NET IDENTITY: índices convencionais exigidos pelo Identity */
CREATE UNIQUE NONCLUSTERED INDEX [UserNameIndex]
ON [dbo].[AspNetUsers] ([NormalizedUserName])
WHERE [NormalizedUserName] IS NOT NULL;
GO

CREATE NONCLUSTERED INDEX [EmailIndex]
ON [dbo].[AspNetUsers] ([NormalizedEmail]);
GO

CREATE UNIQUE NONCLUSTERED INDEX [RoleNameIndex]
ON [dbo].[AspNetRoles] ([NormalizedName])
WHERE [NormalizedName] IS NOT NULL;
GO

CREATE NONCLUSTERED INDEX [IX_AspNetUserRoles_RoleId]
ON [dbo].[AspNetUserRoles] ([RoleId], [UserId]);
GO

CREATE NONCLUSTERED INDEX [IX_AspNetUserClaims_UserId]
ON [dbo].[AspNetUserClaims] ([UserId]);
GO

CREATE NONCLUSTERED INDEX [IX_AspNetRoleClaims_RoleId]
ON [dbo].[AspNetRoleClaims] ([RoleId]);
GO

CREATE NONCLUSTERED INDEX [IX_AspNetUserLogins_UserId]
ON [dbo].[AspNetUserLogins] ([UserId]);
GO

/* TRIP: busca por rota e data; índice reverso atende buscas por destino */
CREATE NONCLUSTERED INDEX [IX_Trip_Route_Departure]
ON [dbo].[Trip] ([OriginAirportId], [DestinyAirportId], [DepartureTime])
INCLUDE ([ArrivalTime], [TotalPrice]);
GO

CREATE NONCLUSTERED INDEX [IX_Trip_Destiny_Departure]
ON [dbo].[Trip] ([DestinyAirportId], [DepartureTime])
INCLUDE ([OriginAirportId], [ArrivalTime], [TotalPrice]);
GO

/* FLIGHT: pesquisa por rota/data e acesso por FKs */
CREATE NONCLUSTERED INDEX [IX_Flight_Route_Departure]
ON [dbo].[Flight] ([OriginAirportId], [DestinyAirportId], [DepartureTime])
INCLUDE ([ArrivalTime], [BasePrice], [AircraftId], [TripId]);
GO

CREATE NONCLUSTERED INDEX [IX_Flight_Destiny_Departure]
ON [dbo].[Flight] ([DestinyAirportId], [DepartureTime])
INCLUDE ([OriginAirportId], [ArrivalTime], [BasePrice], [AircraftId], [TripId]);
GO

CREATE NONCLUSTERED INDEX [IX_Flight_TripId]
ON [dbo].[Flight] ([TripId]);
GO

CREATE NONCLUSTERED INDEX [IX_Flight_AircraftId]
ON [dbo].[Flight] ([AircraftId]);
GO

/* SEAT: assentos pertencentes a uma aeronave */
CREATE NONCLUSTERED INDEX [IX_Seat_Aircraft_SeatNumber]
ON [dbo].[Seat] ([AircraftId], [SeatNumber])
INCLUDE ([Class], [Location], [Side]);
GO

/* FLIGHT SEAT: disponibilidade por voo/status; unicidade preservada */
CREATE NONCLUSTERED INDEX [IX_FlightSeat_Flight_Status]
ON [dbo].[FlightSeat] ([FlightId], [Status])
INCLUDE ([SeatNumber], [Class], [Location], [Side], [AircraftId]);
GO

CREATE NONCLUSTERED INDEX [IX_FlightSeat_AircraftId]
ON [dbo].[FlightSeat] ([AircraftId]);
GO

CREATE UNIQUE NONCLUSTERED INDEX [UX_FlightSeat_FlightId_SeatNumber]
ON [dbo].[FlightSeat] ([FlightId], [SeatNumber])
WHERE [SeatNumber] IS NOT NULL;
GO

/* SCHEDULE: etapas/horários por voo e por aeroporto */
CREATE NONCLUSTERED INDEX [IX_Schedule_Flight_Departure]
ON [dbo].[Schedule] ([FlightId], [DepartureTime])
INCLUDE ([AirportId], [ArrivalTime]);
GO

CREATE NONCLUSTERED INDEX [IX_Schedule_Airport_Departure]
ON [dbo].[Schedule] ([AirportId], [DepartureTime])
INCLUDE ([FlightId], [ArrivalTime]);
GO

/* PURCHASE: histórico por usuário, operações por viagem e integração Asaas */
CREATE NONCLUSTERED INDEX [IX_Purchase_User_Date]
ON [dbo].[Purchase] ([ApplicationUserId], [PurchaseDate] DESC)
INCLUDE ([TripId], [Status], [PurchasePrice], [AsaasPaymentId]);
GO

CREATE NONCLUSTERED INDEX [IX_Purchase_TripId]
ON [dbo].[Purchase] ([TripId]);
GO

CREATE NONCLUSTERED INDEX [IX_Purchase_AsaasPaymentId]
ON [dbo].[Purchase] ([AsaasPaymentId])
WHERE [AsaasPaymentId] IS NOT NULL;
GO

CREATE NONCLUSTERED INDEX [IX_Reservation_User_Date]
ON [dbo].[Reservation] ([ApplicationUserId], [ReservationDate] DESC)
INCLUDE ([FlightSeatId], [PurchaseId], [Status], [Price]);
GO

CREATE NONCLUSTERED INDEX [IX_Reservation_FlightSeatId]
ON [dbo].[Reservation] ([FlightSeatId]);
GO

CREATE UNIQUE NONCLUSTERED INDEX [UX_Reservation_Purchase_FlightSeat]
ON [dbo].[Reservation] ([PurchaseId], [FlightSeatId]);
GO

/* USER REQUEST: solicitações por usuário/vencimento e callback de assinatura */
CREATE NONCLUSTERED INDEX [IX_UserRequest_User_DueDate]
ON [dbo].[UserRequest] ([ApplicationUserId], [DueDate])
INCLUDE ([Price], [AsaasSubscriptionId]);
GO

CREATE NONCLUSTERED INDEX [IX_UserRequest_AsaasSubscriptionId]
ON [dbo].[UserRequest] ([AsaasSubscriptionId])
WHERE [AsaasSubscriptionId] IS NOT NULL;
GO

PRINT 'Banco TransportesDosGuriDB criado com sucesso.';
PRINT 'Estrutura de compras, reservas, voos e assentos atualizada.';
PRINT 'Cascade delete habilitado em Purchase, Reservation (via Purchase) e UserRequest.';
GO
