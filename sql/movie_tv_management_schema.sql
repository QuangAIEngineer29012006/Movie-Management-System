IF DB_ID(N'MovieTVManagementDB') IS NULL CREATE DATABASE MovieTVManagementDB;
GO
USE MovieTVManagementDB;
GO

CREATE TABLE dbo.Users (
 UserID INT IDENTITY(1,1) PRIMARY KEY,
 Email NVARCHAR(255) NOT NULL UNIQUE,
 PasswordHash NVARCHAR(255) NOT NULL,
 Age TINYINT NULL,
 SubscriptionType NVARCHAR(50) NOT NULL DEFAULT N'Free',
 CreatedAt DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
 CONSTRAINT CK_Users_Age CHECK (Age IS NULL OR Age BETWEEN 1 AND 120)
);
CREATE TABLE dbo.AgeRating (
 AgeRatingID INT IDENTITY(1,1) PRIMARY KEY,
 Code NVARCHAR(20) NOT NULL UNIQUE,
 Description NVARCHAR(500) NULL
);
CREATE TABLE dbo.Genre (
 GenreID INT IDENTITY(1,1) PRIMARY KEY,
 GenreName NVARCHAR(100) NOT NULL UNIQUE,
 Description NVARCHAR(500) NULL
);
CREATE TABLE dbo.Tag (
 TagID INT IDENTITY(1,1) PRIMARY KEY,
 TagName NVARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE dbo.Actor (
 ActorID INT IDENTITY(1,1) PRIMARY KEY,
 ActorName NVARCHAR(200) NOT NULL, Gender NVARCHAR(30) NULL,
 BYear SMALLINT NULL, Nationality NVARCHAR(100) NULL,
 Biography NVARCHAR(MAX) NULL, PopularityScore DECIMAL(8,2) NULL,
 CareerStartYear SMALLINT NULL,
 CONSTRAINT CK_Actor_Popularity CHECK (PopularityScore IS NULL OR PopularityScore >= 0)
);
CREATE TABLE dbo.Director (
 DirectorID INT IDENTITY(1,1) PRIMARY KEY,
 DirectorName NVARCHAR(200) NOT NULL, Gender NVARCHAR(30) NULL,
 BYear SMALLINT NULL, Nationality NVARCHAR(100) NULL,
 Biography NVARCHAR(MAX) NULL, PopularityScore DECIMAL(8,2) NULL,
 CareerStartYear SMALLINT NULL,
 CONSTRAINT CK_Director_Popularity CHECK (PopularityScore IS NULL OR PopularityScore >= 0)
);
CREATE TABLE dbo.Awards (
 AwardID INT IDENTITY(1,1) PRIMARY KEY,
 AwardName NVARCHAR(200) NOT NULL,
 AwardType NVARCHAR(100) NULL,
 Organization NVARCHAR(200) NULL
);
GO

CREATE TABLE dbo.Movie (
 MovieID INT IDENTITY(1,1) PRIMARY KEY,
 MovieName NVARCHAR(300) NOT NULL, Description NVARCHAR(MAX) NULL,
 ReleaseDate DATE NULL, Duration SMALLINT NULL,
 Country NVARCHAR(100) NULL, Language NVARCHAR(100) NULL,
 DateAdded DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
 Status NVARCHAR(50) NOT NULL DEFAULT N'Active',
 ViewCount BIGINT NOT NULL DEFAULT 0,
 Budget DECIMAL(19,2) NULL, BoxOffice DECIMAL(19,2) NULL,
 IMDbRating DECIMAL(3,1) NULL, IMDbRatingCount INT NULL,
 PosterURL NVARCHAR(1000) NULL, TrailerURL NVARCHAR(1000) NULL,
 AgeRatingID INT NULL,
 CONSTRAINT FK_Movie_AgeRating FOREIGN KEY (AgeRatingID) REFERENCES dbo.AgeRating(AgeRatingID),
 CONSTRAINT CK_Movie_Duration CHECK (Duration IS NULL OR Duration > 0),
 CONSTRAINT CK_Movie_ViewCount CHECK (ViewCount >= 0),
 CONSTRAINT CK_Movie_Budget CHECK (Budget IS NULL OR Budget >= 0),
 CONSTRAINT CK_Movie_BoxOffice CHECK (BoxOffice IS NULL OR BoxOffice >= 0),
 CONSTRAINT CK_Movie_IMDbRating CHECK (IMDbRating IS NULL OR IMDbRating BETWEEN 0 AND 10),
 CONSTRAINT CK_Movie_IMDbCount CHECK (IMDbRatingCount IS NULL OR IMDbRatingCount >= 0)
);
CREATE TABLE dbo.TVSeries (
 SeriesID INT IDENTITY(1,1) PRIMARY KEY,
 Title NVARCHAR(300) NOT NULL, Description NVARCHAR(MAX) NULL,
 FirstAirDate DATE NULL, LastAirDate DATE NULL,
 Status NVARCHAR(50) NOT NULL DEFAULT N'Upcoming',
 Language NVARCHAR(100) NULL, Country NVARCHAR(100) NULL,
 TrailerURL NVARCHAR(1000) NULL, PosterURL NVARCHAR(1000) NULL,
 IMDbRating DECIMAL(3,1) NULL, IMDbRatingCount INT NULL,
 BoxOffice DECIMAL(19,2) NULL, AgeRatingID INT NULL,
 CONSTRAINT FK_TVSeries_AgeRating FOREIGN KEY (AgeRatingID) REFERENCES dbo.AgeRating(AgeRatingID),
 CONSTRAINT CK_TVSeries_Dates CHECK (LastAirDate IS NULL OR FirstAirDate IS NULL OR LastAirDate >= FirstAirDate),
 CONSTRAINT CK_TVSeries_IMDbRating CHECK (IMDbRating IS NULL OR IMDbRating BETWEEN 0 AND 10),
 CONSTRAINT CK_TVSeries_IMDbCount CHECK (IMDbRatingCount IS NULL OR IMDbRatingCount >= 0),
 CONSTRAINT CK_TVSeries_BoxOffice CHECK (BoxOffice IS NULL OR BoxOffice >= 0)
);
GO

CREATE TABLE dbo.Season (
 SeasonID INT IDENTITY(1,1) PRIMARY KEY,
 SeriesID INT NOT NULL, SeasonNumber SMALLINT NOT NULL,
 SeasonName NVARCHAR(200) NULL, Description NVARCHAR(MAX) NULL,
 ReleaseDate DATE NULL, PosterURL NVARCHAR(1000) NULL,
 CONSTRAINT FK_Season_TVSeries FOREIGN KEY (SeriesID) REFERENCES dbo.TVSeries(SeriesID),
 CONSTRAINT UQ_Season_Series_Number UNIQUE (SeriesID, SeasonNumber),
 CONSTRAINT CK_Season_Number CHECK (SeasonNumber >= 0)
);
CREATE TABLE dbo.Episode (
 EpisodeID INT IDENTITY(1,1) PRIMARY KEY,
 SeasonID INT NOT NULL, EpisodeNumber SMALLINT NOT NULL,
 EpisodeName NVARCHAR(300) NULL, Description NVARCHAR(MAX) NULL,
 Duration SMALLINT NULL, ReleaseDate DATE NULL,
 CONSTRAINT FK_Episode_Season FOREIGN KEY (SeasonID) REFERENCES dbo.Season(SeasonID),
 CONSTRAINT UQ_Episode_Season_Number UNIQUE (SeasonID, EpisodeNumber),
 CONSTRAINT CK_Episode_Number CHECK (EpisodeNumber > 0),
 CONSTRAINT CK_Episode_Duration CHECK (Duration IS NULL OR Duration > 0)
);
GO

CREATE TABLE dbo.MovieGenre (
 MovieID INT NOT NULL, GenreID INT NOT NULL,
 CONSTRAINT PK_MovieGenre PRIMARY KEY (MovieID, GenreID),
 CONSTRAINT FK_MovieGenre_Movie FOREIGN KEY (MovieID) REFERENCES dbo.Movie(MovieID),
 CONSTRAINT FK_MovieGenre_Genre FOREIGN KEY (GenreID) REFERENCES dbo.Genre(GenreID)
);
CREATE TABLE dbo.SeriesGenre (
 SeriesID INT NOT NULL, GenreID INT NOT NULL,
 CONSTRAINT PK_SeriesGenre PRIMARY KEY (SeriesID, GenreID),
 CONSTRAINT FK_SeriesGenre_Series FOREIGN KEY (SeriesID) REFERENCES dbo.TVSeries(SeriesID),
 CONSTRAINT FK_SeriesGenre_Genre FOREIGN KEY (GenreID) REFERENCES dbo.Genre(GenreID)
);
CREATE TABLE dbo.MovieTag (
 MovieID INT NOT NULL, TagID INT NOT NULL,
 CONSTRAINT PK_MovieTag PRIMARY KEY (MovieID, TagID),
 CONSTRAINT FK_MovieTag_Movie FOREIGN KEY (MovieID) REFERENCES dbo.Movie(MovieID),
 CONSTRAINT FK_MovieTag_Tag FOREIGN KEY (TagID) REFERENCES dbo.Tag(TagID)
);
CREATE TABLE dbo.SeriesTag (
 SeriesID INT NOT NULL, TagID INT NOT NULL,
 CONSTRAINT PK_SeriesTag PRIMARY KEY (SeriesID, TagID),
 CONSTRAINT FK_SeriesTag_Series FOREIGN KEY (SeriesID) REFERENCES dbo.TVSeries(SeriesID),
 CONSTRAINT FK_SeriesTag_Tag FOREIGN KEY (TagID) REFERENCES dbo.Tag(TagID)
);
CREATE TABLE dbo.MovieActor (
 MovieID INT NOT NULL, ActorID INT NOT NULL, RoleName NVARCHAR(200) NULL,
 CONSTRAINT PK_MovieActor PRIMARY KEY (MovieID, ActorID),
 CONSTRAINT FK_MovieActor_Movie FOREIGN KEY (MovieID) REFERENCES dbo.Movie(MovieID),
 CONSTRAINT FK_MovieActor_Actor FOREIGN KEY (ActorID) REFERENCES dbo.Actor(ActorID)
);
CREATE TABLE dbo.MovieDirector (
 MovieID INT NOT NULL, DirectorID INT NOT NULL,
 CONSTRAINT PK_MovieDirector PRIMARY KEY (MovieID, DirectorID),
 CONSTRAINT FK_MovieDirector_Movie FOREIGN KEY (MovieID) REFERENCES dbo.Movie(MovieID),
 CONSTRAINT FK_MovieDirector_Director FOREIGN KEY (DirectorID) REFERENCES dbo.Director(DirectorID)
);
CREATE TABLE dbo.SeriesActor (
 SeriesID INT NOT NULL, ActorID INT NOT NULL,
 RoleName NVARCHAR(200) NULL, CharacterType NVARCHAR(100) NULL,
 CONSTRAINT PK_SeriesActor PRIMARY KEY (SeriesID, ActorID),
 CONSTRAINT FK_SeriesActor_Series FOREIGN KEY (SeriesID) REFERENCES dbo.TVSeries(SeriesID),
 CONSTRAINT FK_SeriesActor_Actor FOREIGN KEY (ActorID) REFERENCES dbo.Actor(ActorID)
);
CREATE TABLE dbo.SeriesDirector (
 SeriesDirectorID INT IDENTITY(1,1) PRIMARY KEY,
 SeriesID INT NOT NULL, DirectorID INT NOT NULL,
 RoleType NVARCHAR(100) NULL, SeasonNumber SMALLINT NULL,
 CONSTRAINT FK_SeriesDirector_Series FOREIGN KEY (SeriesID) REFERENCES dbo.TVSeries(SeriesID),
 CONSTRAINT FK_SeriesDirector_Director FOREIGN KEY (DirectorID) REFERENCES dbo.Director(DirectorID),
 CONSTRAINT UQ_SeriesDirector UNIQUE (SeriesID, DirectorID, SeasonNumber),
 CONSTRAINT CK_SeriesDirector_Season CHECK (SeasonNumber IS NULL OR SeasonNumber >= 0)
);
GO

CREATE TABLE dbo.ActorAward (
 ActorID INT NOT NULL, AwardID INT NOT NULL, AwardYear SMALLINT NOT NULL,
 CONSTRAINT PK_ActorAward PRIMARY KEY (ActorID, AwardID, AwardYear),
 CONSTRAINT FK_ActorAward_Actor FOREIGN KEY (ActorID) REFERENCES dbo.Actor(ActorID),
 CONSTRAINT FK_ActorAward_Award FOREIGN KEY (AwardID) REFERENCES dbo.Awards(AwardID)
);
CREATE TABLE dbo.DirectorAward (
 DirectorID INT NOT NULL, AwardID INT NOT NULL, AwardYear SMALLINT NOT NULL,
 CONSTRAINT PK_DirectorAward PRIMARY KEY (DirectorID, AwardID, AwardYear),
 CONSTRAINT FK_DirectorAward_Director FOREIGN KEY (DirectorID) REFERENCES dbo.Director(DirectorID),
 CONSTRAINT FK_DirectorAward_Award FOREIGN KEY (AwardID) REFERENCES dbo.Awards(AwardID)
);
CREATE TABLE dbo.MovieAward (
 MovieID INT NOT NULL, AwardID INT NOT NULL, AwardYear SMALLINT NOT NULL,
 Category NVARCHAR(200) NOT NULL, Result NVARCHAR(30) NOT NULL,
 CONSTRAINT PK_MovieAward PRIMARY KEY (MovieID, AwardID, AwardYear, Category),
 CONSTRAINT FK_MovieAward_Movie FOREIGN KEY (MovieID) REFERENCES dbo.Movie(MovieID),
 CONSTRAINT FK_MovieAward_Award FOREIGN KEY (AwardID) REFERENCES dbo.Awards(AwardID),
 CONSTRAINT CK_MovieAward_Result CHECK (Result IN (N'Winner', N'Nominee'))
);
CREATE TABLE dbo.SeriesAward (
 SeriesID INT NOT NULL, AwardID INT NOT NULL, AwardYear SMALLINT NOT NULL,
 Category NVARCHAR(200) NOT NULL, Result NVARCHAR(30) NOT NULL,
 CONSTRAINT PK_SeriesAward PRIMARY KEY (SeriesID, AwardID, AwardYear, Category),
 CONSTRAINT FK_SeriesAward_Series FOREIGN KEY (SeriesID) REFERENCES dbo.TVSeries(SeriesID),
 CONSTRAINT FK_SeriesAward_Award FOREIGN KEY (AwardID) REFERENCES dbo.Awards(AwardID),
 CONSTRAINT CK_SeriesAward_Result CHECK (Result IN (N'Winner', N'Nominee'))
);
GO

CREATE TABLE dbo.UserMovieRating (
 UserID INT NOT NULL, MovieID INT NOT NULL, Score DECIMAL(3,1) NOT NULL,
 RatingTime DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
 ReviewTitle NVARCHAR(250) NULL, ReviewContent NVARCHAR(MAX) NULL,
 IsSpoiler BIT NOT NULL DEFAULT 0, UpdatedAt DATETIME2(0) NULL,
 CONSTRAINT PK_UserMovieRating PRIMARY KEY (UserID, MovieID),
 CONSTRAINT FK_UserMovieRating_User FOREIGN KEY (UserID) REFERENCES dbo.Users(UserID),
 CONSTRAINT FK_UserMovieRating_Movie FOREIGN KEY (MovieID) REFERENCES dbo.Movie(MovieID),
 CONSTRAINT CK_UserMovieRating_Score CHECK (Score BETWEEN 0 AND 10)
);
CREATE TABLE dbo.UserSeriesRating (
 UserID INT NOT NULL, SeriesID INT NOT NULL, Score DECIMAL(3,1) NOT NULL,
 RatingTime DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
 ReviewTitle NVARCHAR(250) NULL, ReviewContent NVARCHAR(MAX) NULL,
 IsSpoiler BIT NOT NULL DEFAULT 0, UpdatedAt DATETIME2(0) NULL,
 CONSTRAINT PK_UserSeriesRating PRIMARY KEY (UserID, SeriesID),
 CONSTRAINT FK_UserSeriesRating_User FOREIGN KEY (UserID) REFERENCES dbo.Users(UserID),
 CONSTRAINT FK_UserSeriesRating_Series FOREIGN KEY (SeriesID) REFERENCES dbo.TVSeries(SeriesID),
 CONSTRAINT CK_UserSeriesRating_Score CHECK (Score BETWEEN 0 AND 10)
);
GO

CREATE TABLE dbo.UserMovieWatch (
 UserID INT NOT NULL, MovieID INT NOT NULL, WatchDate DATETIME2(0) NULL,
 WatchDuration INT NOT NULL DEFAULT 0, Progress DECIMAL(5,2) NOT NULL DEFAULT 0,
 IsCompleted BIT NOT NULL DEFAULT 0,
 CONSTRAINT PK_UserMovieWatch PRIMARY KEY (UserID, MovieID),
 CONSTRAINT FK_UserMovieWatch_User FOREIGN KEY (UserID) REFERENCES dbo.Users(UserID),
 CONSTRAINT FK_UserMovieWatch_Movie FOREIGN KEY (MovieID) REFERENCES dbo.Movie(MovieID),
 CONSTRAINT CK_UserMovieWatch_Duration CHECK (WatchDuration >= 0),
 CONSTRAINT CK_UserMovieWatch_Progress CHECK (Progress BETWEEN 0 AND 100)
);
CREATE TABLE dbo.UserEpisodeWatch (
 UserID INT NOT NULL, EpisodeID INT NOT NULL, WatchDate DATETIME2(0) NULL,
 WatchDuration INT NOT NULL DEFAULT 0, Progress DECIMAL(5,2) NOT NULL DEFAULT 0,
 IsCompleted BIT NOT NULL DEFAULT 0,
 CONSTRAINT PK_UserEpisodeWatch PRIMARY KEY (UserID, EpisodeID),
 CONSTRAINT FK_UserEpisodeWatch_User FOREIGN KEY (UserID) REFERENCES dbo.Users(UserID),
 CONSTRAINT FK_UserEpisodeWatch_Episode FOREIGN KEY (EpisodeID) REFERENCES dbo.Episode(EpisodeID),
 CONSTRAINT CK_UserEpisodeWatch_Duration CHECK (WatchDuration >= 0),
 CONSTRAINT CK_UserEpisodeWatch_Progress CHECK (Progress BETWEEN 0 AND 100)
);
GO

CREATE TABLE dbo.MovieWatchHistory (
 WatchHistoryID BIGINT IDENTITY(1,1) PRIMARY KEY,
 UserID INT NOT NULL, MovieID INT NOT NULL,
 StartedAt DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
 FinishedAt DATETIME2(0) NULL, WatchedDuration INT NOT NULL DEFAULT 0,
 CONSTRAINT FK_MovieWatchHistory_User FOREIGN KEY (UserID) REFERENCES dbo.Users(UserID),
 CONSTRAINT FK_MovieWatchHistory_Movie FOREIGN KEY (MovieID) REFERENCES dbo.Movie(MovieID),
 CONSTRAINT CK_MovieWatchHistory_Duration CHECK (WatchedDuration >= 0),
 CONSTRAINT CK_MovieWatchHistory_Time CHECK (FinishedAt IS NULL OR FinishedAt >= StartedAt)
);
CREATE TABLE dbo.EpisodeWatchHistory (
 WatchHistoryID BIGINT IDENTITY(1,1) PRIMARY KEY,
 UserID INT NOT NULL, EpisodeID INT NOT NULL,
 StartedAt DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
 FinishedAt DATETIME2(0) NULL, WatchedDuration INT NOT NULL DEFAULT 0,
 CONSTRAINT FK_EpisodeWatchHistory_User FOREIGN KEY (UserID) REFERENCES dbo.Users(UserID),
 CONSTRAINT FK_EpisodeWatchHistory_Episode FOREIGN KEY (EpisodeID) REFERENCES dbo.Episode(EpisodeID),
 CONSTRAINT CK_EpisodeWatchHistory_Duration CHECK (WatchedDuration >= 0),
 CONSTRAINT CK_EpisodeWatchHistory_Time CHECK (FinishedAt IS NULL OR FinishedAt >= StartedAt)
);
GO

CREATE TABLE dbo.UserMovieWatchlist (
 UserID INT NOT NULL, MovieID INT NOT NULL, AddedAt DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
 CONSTRAINT PK_UserMovieWatchlist PRIMARY KEY (UserID, MovieID),
 CONSTRAINT FK_UserMovieWatchlist_User FOREIGN KEY (UserID) REFERENCES dbo.Users(UserID),
 CONSTRAINT FK_UserMovieWatchlist_Movie FOREIGN KEY (MovieID) REFERENCES dbo.Movie(MovieID)
);
CREATE TABLE dbo.UserSeriesWatchlist (
 UserID INT NOT NULL, SeriesID INT NOT NULL, AddedAt DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
 CONSTRAINT PK_UserSeriesWatchlist PRIMARY KEY (UserID, SeriesID),
 CONSTRAINT FK_UserSeriesWatchlist_User FOREIGN KEY (UserID) REFERENCES dbo.Users(UserID),
 CONSTRAINT FK_UserSeriesWatchlist_Series FOREIGN KEY (SeriesID) REFERENCES dbo.TVSeries(SeriesID)
);
CREATE TABLE dbo.UserMovieFavourite (
 UserID INT NOT NULL, MovieID INT NOT NULL, CreatedAt DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
 CONSTRAINT PK_UserMovieFavourite PRIMARY KEY (UserID, MovieID),
 CONSTRAINT FK_UserMovieFavourite_User FOREIGN KEY (UserID) REFERENCES dbo.Users(UserID),
 CONSTRAINT FK_UserMovieFavourite_Movie FOREIGN KEY (MovieID) REFERENCES dbo.Movie(MovieID)
);
CREATE TABLE dbo.UserSeriesFavourite (
 UserID INT NOT NULL, SeriesID INT NOT NULL, CreatedAt DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
 CONSTRAINT PK_UserSeriesFavourite PRIMARY KEY (UserID, SeriesID),
 CONSTRAINT FK_UserSeriesFavourite_User FOREIGN KEY (UserID) REFERENCES dbo.Users(UserID),
 CONSTRAINT FK_UserSeriesFavourite_Series FOREIGN KEY (SeriesID) REFERENCES dbo.TVSeries(SeriesID)
);
GO

CREATE INDEX IX_Movie_MovieName ON dbo.Movie(MovieName);
CREATE INDEX IX_TVSeries_Title ON dbo.TVSeries(Title);
CREATE INDEX IX_Episode_SeasonID ON dbo.Episode(SeasonID);
CREATE INDEX IX_MovieWatchHistory_User_StartedAt ON dbo.MovieWatchHistory(UserID, StartedAt DESC);
CREATE INDEX IX_EpisodeWatchHistory_User_StartedAt ON dbo.EpisodeWatchHistory(UserID, StartedAt DESC);
GO

SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO
