CREATE DATABASE SportsLeagueDB;
GO
USE SportsLeagueDB;
GO
CREATE TABLE Team (
    TeamID INT IDENTITY PRIMARY KEY,
    TeamName NVARCHAR(100) NOT NULL,
    CoachName NVARCHAR(100) NOT NULL,
    FoundedYear INT NOT NULL
);
GO
CREATE TABLE Player (
    PlayerID INT IDENTITY PRIMARY KEY,
    TeamID INT NOT NULL,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    Position NVARCHAR(50) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Nationality NVARCHAR(50) NOT NULL,
    JoinedOn DATE NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_Player_Team FOREIGN KEY (TeamID) REFERENCES Team(TeamID)
);
GO
CREATE TABLE Match (
    MatchID INT IDENTITY PRIMARY KEY,
    HomeTeamID INT NOT NULL,
    AwayTeamID INT NOT NULL,
    MatchDate DATETIME NOT NULL,
    Stadium NVARCHAR(100) NOT NULL,
    HomeTeamScore INT,
    AwayTeamScore INT,
    MatchStatus NVARCHAR(50) DEFAULT 'Scheduled', -- Possible values: 'Scheduled', 'Completed', 'Postponed'
    CONSTRAINT FK_Match_HomeTeam FOREIGN KEY (HomeTeamID) REFERENCES Team(TeamID),
    CONSTRAINT FK_Match_AwayTeam FOREIGN KEY (AwayTeamID) REFERENCES Team(TeamID)
);
GO
CREATE TABLE PlayerStats (
    StatID INT IDENTITY PRIMARY KEY,
    MatchID INT NOT NULL,
    PlayerID INT NOT NULL,
    Goals INT DEFAULT 0,
    Assists INT DEFAULT 0,
    YellowCards INT DEFAULT 0,
    RedCards INT DEFAULT 0,
    MinutesPlayed INT NOT NULL,
    CONSTRAINT FK_PlayerStats_Match FOREIGN KEY (MatchID) REFERENCES Match(MatchID),
    CONSTRAINT FK_PlayerStats_Player FOREIGN KEY (PlayerID) REFERENCES Player(PlayerID)
);
GO
CREATE TABLE Tournament (
    TournamentID INT IDENTITY PRIMARY KEY,
    TournamentName NVARCHAR(100) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Location NVARCHAR(100) NOT NULL
);
GO
CREATE TABLE TournamentMatch (
    TournamentMatchID INT IDENTITY PRIMARY KEY,
    TournamentID INT NOT NULL,
    HomeTeamID INT NOT NULL,
    AwayTeamID INT NOT NULL,
    MatchDate DATETIME NOT NULL,
    HomeTeamScore INT,
    AwayTeamScore INT,
    CONSTRAINT FK_TournamentMatch_Tournament FOREIGN KEY (TournamentID) REFERENCES Tournament(TournamentID),
    CONSTRAINT FK_TournamentMatch_HomeTeam FOREIGN KEY (HomeTeamID) REFERENCES Team(TeamID),
    CONSTRAINT FK_TournamentMatch_AwayTeam FOREIGN KEY (AwayTeamID) REFERENCES Team(TeamID)
);
GO
SELECT
    T.TeamName,
    COUNT(CASE WHEN M.HomeTeamScore > M.AwayTeamScore THEN 1 END) AS HomeWins,
    COUNT(CASE WHEN M.AwayTeamScore > M.HomeTeamScore THEN 1 END) AS AwayWins,
    COUNT(CASE WHEN M.HomeTeamScore = M.AwayTeamScore THEN 1 END) AS Draws
FROM
    Team T
LEFT JOIN
    Match M ON M.HomeTeamID = T.TeamID OR M.AwayTeamID = T.TeamID
GROUP BY
    T.TeamName;
GO
SELECT
    P.FirstName + ' ' + P.LastName AS PlayerName,
    SUM(PS.Goals) AS TotalGoals,
    SUM(PS.Assists) AS TotalAssists,
    SUM(PS.YellowCards) AS TotalYellowCards,
    SUM(PS.RedCards) AS TotalRedCards
FROM
    PlayerStats PS
JOIN
    Player P ON PS.PlayerID = P.PlayerID
GROUP BY
    P.FirstName, P.LastName
ORDER BY
    TotalGoals DESC;
GO








