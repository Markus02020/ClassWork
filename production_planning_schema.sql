CREATE TABLE Workshops (
    WorkshopID int PRIMARY KEY,
    Name varchar(100) NOT NULL UNIQUE CHECK (Name <> ''),
    Location varchar(150)
);

CREATE TABLE WorkstationTypes (
    TypeID int PRIMARY KEY,
    TypeName varchar(100) NOT NULL UNIQUE CHECK (TypeName <> ''),
    Description varchar(255)
);

CREATE TABLE Workstations (
    WorkstationID int PRIMARY KEY,
    InventoryNumber varchar(50) NOT NULL UNIQUE CHECK (InventoryNumber <> ''),
    Name varchar(100) NOT NULL CHECK (Name <> ''),
    WorkshopID int NOT NULL,
    TypeID int NOT NULL,
    IsActive bit NOT NULL DEFAULT 1,
    FOREIGN KEY (WorkshopID) REFERENCES Workshops (WorkshopID),
    FOREIGN KEY (TypeID) REFERENCES WorkstationTypes (TypeID)
);

CREATE TABLE Employees (
    EmployeeID int PRIMARY KEY,
    FullName varchar(150) NOT NULL CHECK (FullName <> ''),
    Position varchar(100) NOT NULL CHECK (Position <> ''),
    QualificationGrade int NOT NULL CHECK (QualificationGrade >= 1 AND QualificationGrade <= 6)
);

CREATE TABLE ProductCategories (
    CategoryID int PRIMARY KEY,
    CategoryName varchar(100) NOT NULL UNIQUE CHECK (CategoryName <> '')
);

CREATE TABLE Products (
    ProductID int PRIMARY KEY,
    ArticleNumber varchar(50) NOT NULL UNIQUE CHECK (ArticleNumber <> ''),
    ProductName varchar(150) NOT NULL CHECK (ProductName <> ''),
    CategoryID int NOT NULL,
    UnitOfMeasure varchar(20) NOT NULL DEFAULT 'шт.',
    FOREIGN KEY (CategoryID) REFERENCES ProductCategories (CategoryID)
);

CREATE TABLE TimeNorms (
    ProductID int NOT NULL,
    WorkstationID int NOT NULL,
    OperationSequence int NOT NULL CHECK (OperationSequence > 0),
    NormMinutesPerUnit numeric(10, 2) NOT NULL CHECK (NormMinutesPerUnit > 0),
    PRIMARY KEY (ProductID, WorkstationID),
    FOREIGN KEY (ProductID) REFERENCES Products (ProductID),
    FOREIGN KEY (WorkstationID) REFERENCES Workstations (WorkstationID),
    UNIQUE (ProductID, OperationSequence)
);

CREATE TABLE ProductionPlans (
    PlanID int PRIMARY KEY,
    PlanPeriodStart date NOT NULL,
    PlanPeriodEnd date NOT NULL,
    Status varchar(30) NOT NULL DEFAULT 'Черновик',
    CHECK (PlanPeriodEnd >= PlanPeriodStart)
);

CREATE TABLE PlanItems (
    PlanItemID int PRIMARY KEY,
    PlanID int NOT NULL,
    ProductID int NOT NULL,
    PlannedQuantity int NOT NULL CHECK (PlannedQuantity > 0),
    Priority int NOT NULL DEFAULT 1 CHECK (Priority >= 1 AND Priority <= 5),
    FOREIGN KEY (PlanID) REFERENCES ProductionPlans (PlanID),
    FOREIGN KEY (ProductID) REFERENCES Products (ProductID),
    UNIQUE (PlanID, ProductID)
);

CREATE TABLE TimeReserves (
    ReserveID int PRIMARY KEY,
    WorkstationID int NOT NULL,
    ShiftDate date NOT NULL,
    AvailableMinutes int NOT NULL CHECK (AvailableMinutes >= 0),
    ReservedMinutes int NOT NULL DEFAULT 0 CHECK (ReservedMinutes >= 0),
    FOREIGN KEY (WorkstationID) REFERENCES Workstations (WorkstationID),
    UNIQUE (WorkstationID, ShiftDate),
    CHECK (ReservedMinutes <= AvailableMinutes)
);

CREATE TABLE WorkstationAssignments (
    AssignmentID int PRIMARY KEY,
    PlanItemID int NOT NULL,
    WorkstationID int NOT NULL,
    EmployeeID int,
    ShiftDate date NOT NULL,
    AssignedQuantity int NOT NULL CHECK (AssignedQuantity > 0),
    TotalRequiredMinutes numeric(10, 2) NOT NULL CHECK (TotalRequiredMinutes > 0),
    Status varchar(30) NOT NULL DEFAULT 'Сформировано',
    FOREIGN KEY (PlanItemID) REFERENCES PlanItems (PlanItemID),
    FOREIGN KEY (WorkstationID) REFERENCES Workstations (WorkstationID),
    FOREIGN KEY (EmployeeID) REFERENCES Employees (EmployeeID)
);
