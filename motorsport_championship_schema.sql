CREATE TABLE Teams (
    TeamID int PRIMARY KEY,
    TeamName varchar(100) NOT NULL UNIQUE CHECK (TeamName <> ''),
    Country varchar(50) NOT NULL CHECK (Country <> ''),
    TeamPrincipal varchar(100) NOT NULL CHECK (TeamPrincipal <> '')
);

CREATE TABLE Drivers (
    DriverID int PRIMARY KEY,
    FullName varchar(150) NOT NULL CHECK (FullName <> ''),
    LicenseNumber varchar(50) NOT NULL UNIQUE CHECK (LicenseNumber <> ''),
    BirthDate date NOT NULL,
    TeamID int NOT NULL,
    FOREIGN KEY (TeamID) REFERENCES Teams (TeamID)
);

CREATE TABLE CarClasses (
    ClassID int PRIMARY KEY,
    ClassName varchar(50) NOT NULL UNIQUE CHECK (ClassName <> ''),
    MinWeightKg int NOT NULL CHECK (MinWeightKg > 0)
);

CREATE TABLE CarModels (
    ModelID int PRIMARY KEY,
    ModelName varchar(100) NOT NULL UNIQUE CHECK (ModelName <> ''),
    ClassID int NOT NULL,
    FOREIGN KEY (ClassID) REFERENCES CarClasses (ClassID)
);

CREATE TABLE Cars (
    CarID int PRIMARY KEY,
    ChassisNumber varchar(50) NOT NULL UNIQUE CHECK (ChassisNumber <> ''),
    ModelID int NOT NULL,
    TeamID int NOT NULL,
    FOREIGN KEY (ModelID) REFERENCES CarModels (ModelID),
    FOREIGN KEY (TeamID) REFERENCES Teams (TeamID)
);

CREATE TABLE Tracks (
    TrackID int PRIMARY KEY,
    TrackName varchar(100) NOT NULL UNIQUE CHECK (TrackName <> ''),
    City varchar(100) NOT NULL CHECK (City <> ''),
    LengthMeters int NOT NULL CHECK (LengthMeters > 0),
    TurnsCount int NOT NULL CHECK (TurnsCount > 0)
);

CREATE TABLE Seasons (
    SeasonID int PRIMARY KEY,
    SeasonYear int NOT NULL UNIQUE CHECK (SeasonYear >= 1950),
    ChampionshipName varchar(150) NOT NULL CHECK (ChampionshipName <> '')
);

CREATE TABLE Stages (
    StageID int PRIMARY KEY,
    SeasonID int NOT NULL,
    TrackID int NOT NULL,
    StageNumber int NOT NULL CHECK (StageNumber > 0),
    StageName varchar(100) NOT NULL CHECK (StageName <> ''),
    StageDate date NOT NULL,
    FOREIGN KEY (SeasonID) REFERENCES Seasons (SeasonID),
    FOREIGN KEY (TrackID) REFERENCES Tracks (TrackID),
    UNIQUE (SeasonID, StageNumber)
);

CREATE TABLE BalanceOfPerformance (
    BopID int PRIMARY KEY,
    StageID int NOT NULL,
    ModelID int NOT NULL,
    PowerAdjust numeric(5, 2) NOT NULL DEFAULT 0.00 CHECK (PowerAdjust >= -100.00 AND PowerAdjust <= 100.00),
    WeightPenalty int NOT NULL DEFAULT 0 CHECK (WeightPenalty >= -30 AND WeightPenalty <= 30),
    FuelTankCapacity int NOT NULL DEFAULT 100 CHECK (FuelTankCapacity > 0 AND FuelTankCapacity <= 100),
    FOREIGN KEY (StageID) REFERENCES Stages (StageID),
    FOREIGN KEY (ModelID) REFERENCES CarModels (ModelID),
    UNIQUE (StageID, ModelID)
);

CREATE TABLE Sessions (
    SessionID int PRIMARY KEY,
    StageID int NOT NULL,
    SessionType varchar(30) NOT NULL CHECK (SessionType IN ('Практика', 'Квалификация', 'Спринт', 'Гонка')),
    LapsPlanned int NOT NULL CHECK (LapsPlanned > 0),
    FOREIGN KEY (StageID) REFERENCES Stages (StageID),
    UNIQUE (StageID, SessionType)
);

CREATE TABLE StageEntries (
    StageID int NOT NULL,
    DriverID int NOT NULL,
    CarID int NOT NULL,
    RacingNumber int NOT NULL CHECK (RacingNumber > 0),
    PRIMARY KEY (StageID, DriverID),
    FOREIGN KEY (StageID) REFERENCES Stages (StageID),
    FOREIGN KEY (DriverID) REFERENCES Drivers (DriverID),
    FOREIGN KEY (CarID) REFERENCES Cars (CarID),
    UNIQUE (StageID, RacingNumber),
    UNIQUE (StageID, CarID)
);

CREATE TABLE RaceResults (
    ResultID int PRIMARY KEY,
    SessionID int NOT NULL,
    DriverID int NOT NULL,
    StartPosition int NOT NULL CHECK (StartPosition > 0),
    FinishPosition int NOT NULL CHECK (FinishPosition > 0),
    LapsCompleted int NOT NULL CHECK (LapsCompleted >= 0),
    BestLapMs int CHECK (BestLapMs > 0),
    PointsEarned int NOT NULL DEFAULT 0 CHECK (PointsEarned >= 0),
    FinishStatus varchar(30) NOT NULL DEFAULT 'Финиш' CHECK (FinishStatus IN ('Финиш', 'Сход', 'Дисквалификация', 'Не стартовал')),
    FOREIGN KEY (SessionID) REFERENCES Sessions (SessionID),
    FOREIGN KEY (DriverID) REFERENCES Drivers (DriverID),
    UNIQUE (SessionID, DriverID)
);

CREATE TABLE Penalties (
    PenaltyID int PRIMARY KEY,
    SessionID int NOT NULL,
    DriverID int NOT NULL,
    Reason varchar(200) NOT NULL CHECK (Reason <> ''),
    TimePenaltySec int NOT NULL DEFAULT 0 CHECK (TimePenaltySec >= 0),
    PositionPenalty int NOT NULL DEFAULT 0 CHECK (PositionPenalty >= 0),
    FOREIGN KEY (SessionID) REFERENCES Sessions (SessionID),
    FOREIGN KEY (DriverID) REFERENCES Drivers (DriverID)
);
