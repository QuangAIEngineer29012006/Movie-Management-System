CREATE DATABASE MovieDB;


USE MovieDB;








CREATE TABLE Users (
    UserID INT  PRIMARY KEY,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Password VARCHAR(255) NOT NULL,
    Age INT,
    SubscriptionType VARCHAR(50),
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE Movie (
    MovieID INT  PRIMARY KEY,
    Title VARCHAR(200) NOT NULL,
    Description TEXT,
    ReleaseYear INT,
    Duration INT, -- phút
    PosterURL VARCHAR(255),
    TrailerURL VARCHAR(255),
    AgeRatingID INT
);


CREATE TABLE AgeRating (
    AgeRatingID INT  PRIMARY KEY,
    Code VARCHAR(10), -- PG, R, PG-13
    Description VARCHAR(255)
);
ALTER TABLE Movie
ADD CONSTRAINT fk_movie_agerating
FOREIGN KEY (AgeRatingID) REFERENCES AgeRating(AgeRatingID);

CREATE TABLE Actor (
    ActorID INT  PRIMARY KEY,
    ActorName VARCHAR(100),
    BirthDate DATE,
    Nationality VARCHAR(50)
);


CREATE TABLE Director (
    DirectorID INT  PRIMARY KEY,
    DirectorName VARCHAR(100),
    BirthDate DATE,
    Nationality VARCHAR(50)
);


CREATE TABLE Genre (
    GenreID INT  PRIMARY KEY,
    GenreName VARCHAR(50) UNIQUE
);


CREATE TABLE Tag (
    TagID INT  PRIMARY KEY,
    TagName VARCHAR(50) UNIQUE
);


CREATE TABLE Award (
    AwardID INT  PRIMARY KEY,
    AwardName VARCHAR(100),
    Organization VARCHAR(100)
);

//----------------------------------------------------------

CREATE TABLE MovieActor (
    MovieID INT,
    ActorID INT,
    RoleName VARCHAR(100),
    PRIMARY KEY (MovieID, ActorID),
    FOREIGN KEY (MovieID) REFERENCES Movie(MovieID),
    FOREIGN KEY (ActorID) REFERENCES Actor(ActorID)
);


CREATE TABLE MovieDirector (
    MovieID INT,
    DirectorID INT,
    PRIMARY KEY (MovieID, DirectorID),
    FOREIGN KEY (MovieID) REFERENCES Movie(MovieID),
    FOREIGN KEY (DirectorID) REFERENCES Director(DirectorID)
);


CREATE TABLE MovieGenre (
    MovieID INT,
    GenreID INT,
    PRIMARY KEY (MovieID, GenreID),
    FOREIGN KEY (MovieID) REFERENCES Movie(MovieID),
    FOREIGN KEY (GenreID) REFERENCES Genre(GenreID)
);


CREATE TABLE MovieTag (
    MovieID INT,
    TagID INT,
    PRIMARY KEY (MovieID, TagID),
    FOREIGN KEY (MovieID) REFERENCES Movie(MovieID),
    FOREIGN KEY (TagID) REFERENCES Tag(TagID)
);


CREATE TABLE UserRating (
    UserID INT,
    MovieID INT,
    Score INT CHECK (Score BETWEEN 1 AND 5),
    RatingTime DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (UserID, MovieID),
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (MovieID) REFERENCES Movie(MovieID)
);


CREATE TABLE UserWatch (
    UserID INT,
    MovieID INT,
    WatchDuration INT,
    Progress FLOAT,
    IsCompleted BIT,
    PRIMARY KEY (UserID, MovieID),
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (MovieID) REFERENCES Movie(MovieID)
);


CREATE TABLE UserFavourite (
    UserID INT,
    MovieID INT,
    AddedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (UserID, MovieID),
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (MovieID) REFERENCES Movie(MovieID)
);


CREATE TABLE ActorAward (
    ActorID INT,
    AwardID INT,
    AwardYear INT,
    PRIMARY KEY (ActorID, AwardID),
    FOREIGN KEY (ActorID) REFERENCES Actor(ActorID),
    FOREIGN KEY (AwardID) REFERENCES Award(AwardID)
);


CREATE TABLE DirectorAward (
    DirectorID INT,
    AwardID INT,
    AwardYear INT,
    PRIMARY KEY (DirectorID, AwardID),
    FOREIGN KEY (DirectorID) REFERENCES Director(DirectorID),
    FOREIGN KEY (AwardID) REFERENCES Award(AwardID)
);


CREATE TABLE MovieAward (
    MovieID INT,
    AwardID INT,
    AwardYear INT,
    PRIMARY KEY (MovieID, AwardID),
    FOREIGN KEY (MovieID) REFERENCES Movie(MovieID),
    FOREIGN KEY (AwardID) REFERENCES Award(AwardID)
);






































