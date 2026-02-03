CREATE TABLE users (
    USER_ID INT PRIMARY KEY,
    USER_NAME VARCHAR(20) NOT NULL,
    USER_STATUS VARCHAR(20) NOT NULL
);
CREATE TABLE logins (
    USER_ID INT,
    LOGIN_TIMESTAMP DATETIME NOT NULL,
    SESSION_ID INT PRIMARY KEY,
    SESSION_SCORE INT,
    FOREIGN KEY (USER_ID) REFERENCES USERS(USER_ID)
);
-- Users Table
INSERT INTO USERS VALUES (1, 'Alice', 'Active');
INSERT INTO USERS VALUES (2, 'Bob', 'Inactive');
INSERT INTO USERS VALUES (3, 'Charlie', 'Active');
INSERT INTO USERS  VALUES (4, 'David', 'Active');
INSERT INTO USERS  VALUES (5, 'Eve', 'Inactive');
INSERT INTO USERS  VALUES (6, 'Frank', 'Active');
INSERT INTO USERS  VALUES (7, 'Grace', 'Inactive');
INSERT INTO USERS  VALUES (8, 'Heidi', 'Active');
INSERT INTO USERS VALUES (9, 'Ivan', 'Inactive');
INSERT INTO USERS VALUES (10, 'Judy', 'Active');

-- Logins Table 

INSERT INTO LOGINS  VALUES (1, '2023-07-15 09:30:00', 1001, 85);
INSERT INTO LOGINS VALUES (2, '2023-07-22 10:00:00', 1002, 90);
INSERT INTO LOGINS VALUES (3, '2023-08-10 11:15:00', 1003, 75);
INSERT INTO LOGINS VALUES (4, '2023-08-20 14:00:00', 1004, 88);
INSERT INTO LOGINS  VALUES (5, '2023-09-05 16:45:00', 1005, 82);

INSERT INTO LOGINS  VALUES (6, '2023-10-12 08:30:00', 1006, 77);
INSERT INTO LOGINS  VALUES (7, '2023-11-18 09:00:00', 1007, 81);
INSERT INTO LOGINS VALUES (8, '2023-12-01 10:30:00', 1008, 84);
INSERT INTO LOGINS  VALUES (9, '2023-12-15 13:15:00', 1009, 79);


-- 2024 Q1
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (1, '2024-01-10 07:45:00', 1011, 86);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (2, '2024-01-25 09:30:00', 1012, 89);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (3, '2024-02-05 11:00:00', 1013, 78);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (4, '2024-03-01 14:30:00', 1014, 91);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (5, '2024-03-15 16:00:00', 1015, 83);

INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (6, '2024-04-12 08:00:00', 1016, 80);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (7, '2024-05-18 09:15:00', 1017, 82);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (8, '2024-05-28 10:45:00', 1018, 87);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (9, '2024-06-15 13:30:00', 1019, 76);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (10, '2024-06-25 15:00:00', 1010, 92);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (10, '2024-06-26 15:45:00', 1020, 93);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (10, '2024-06-27 15:00:00', 1021, 92);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (10, '2024-06-28 15:45:00', 1022, 93);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (1, '2024-01-10 07:45:00', 1101, 86);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (3, '2024-01-25 09:30:00', 1102, 89);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (5, '2024-01-15 11:00:00', 1103, 78);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (2, '2023-11-10 07:45:00', 1201, 82);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (4, '2023-11-25 09:30:00', 1202, 84);
INSERT INTO LOGINS (USER_ID, LOGIN_TIMESTAMP, SESSION_ID, SESSION_SCORE) VALUES (6, '2023-11-15 11:00:00', 1203, 80);


----- Management wants to see all the users that did not login in the past five months. 
----- return : username

SELECT USER_ID, MAX(LOGIN_TIMESTAMP) --------DATEADD(MONTH, -5,GETDATE())
FROM logins
GROUP BY USER_ID
HAVING MAX(LOGIN_TIMESTAMP) < DATEADD(MONTH, -5,GETDATE())


-------- for the business units quarterly analysis, calculate how many users and how many sessions were at each quarter 
------order by quater by newest to oldest
------return: first day of the quarter, user_cnt, session_cnt

SELECT DATEPART(quarter, LOGIN_TIMESTAMP) AS quarter_number, COUNT(*) AS sessions_number, COUNT(DISTINCT USER_ID) AS user_cnt, MIN(LOGIN_TIMESTAMP) AS quater_first_login, DATETRUNC(quarter, MIN(LOGIN_TIMESTAMP)) AS first_quarter_date 
FROM logins
GROUP BY DATEPART(quarter, LOGIN_TIMESTAMP)
-------------------

SELECT DATETRUNC(quarter, MIN(LOGIN_TIMESTAMP)) AS first_quarter_date, COUNT(DISTINCT USER_ID) AS user_cnt, COUNT(*) AS sessions_number
FROM logins
GROUP BY DATEPART(quarter, LOGIN_TIMESTAMP)
ORDER BY first_quarter_date

 ----- Display user id's that log-in in January 2024 and did not login on November 2023
 --- return : user_id
 SELECT Distinct USER_ID
 FROM logins
 WHERE LOGIN_TIMESTAMP BETWEEN '2024-01-01' AND '2024-01-31'
 AND USER_ID NOT IN (SELECT USER_ID FROM logins WHERE LOGIN_TIMESTAMP BETWEEN '2024-11-01' AND '2024-11-30')
 

 ----- Add to the query of 2 the percentage change in sessions from last quarter.
 ----Return: first day of the quarter, session_cnt, session_cnt_prev, session_percentage_change

with cte as (SELECT DATETRUNC(quarter, MIN(LOGIN_TIMESTAMP)) AS first_quarter_date, COUNT(DISTINCT USER_ID) AS user_cnt, COUNT(*) AS sessions_number
FROM logins
GROUP BY DATEPART(quarter, LOGIN_TIMESTAMP)
)
SELECT * , LAG (sessions_number, 1) OVER (ORDER BY first_quarter_date) AS prev_session_cnt, (sessions_number - (LAG (sessions_number, 1) OVER (ORDER BY first_quarter_date))) *100.0 / LAG (sessions_number, 1) OVER (ORDER BY first_quarter_date)
FROM cte

----Display the user that had highest sessions score (max) for each day -
--- return date, username, score
with cte as ( SELECT USER_ID, CAST(LOGIN_TIMESTAMP AS date) AS login_date, SUM (session_score) AS Score
FROM logins
GROUP BY USER_ID, CAST(LOGIN_TIMESTAMP AS date)
----ORDER BY CAST(LOGIN_TIMESTAMP AS date) 
)
SELECT * 
FROM (SELECT * , ROW_NUMBER() OVER(partition by login_date ORDER BY Score DESC) AS rn
FROM cte ) AS a
WHERE rn = 1

------ To identify our best users - return the users that had a session on every single day since their first login.
--- Return : USER_ID

SELECT USER_ID, MIN( cast (LOGIN_TIMESTAMP AS date) )AS first_login, DATEDIFF(day, MIN(cast (LOGIN_TIMESTAMP AS date) ), getdate()) +1 AS number_of_login_days_required, COUNT (DISTINCT cast(LOGIN_TIMESTAMP AS date) ) AS no_of_login_days
FROM logins
GROUP BY USER_ID
HAVING DATEDIFF(day, MIN(cast (LOGIN_TIMESTAMP AS date) ), getdate()) +1  = COUNT (DISTINCT cast(LOGIN_TIMESTAMP AS date) )
ORDER BY USER_ID

---- On what dates there were no login at all?
--- return : login_dates
with cte as ( SELECT MIN ( cast(LOGIN_TIMESTAMP AS DATE) ) AS first_date, cast ( getdate() AS date ) AS last_date
FROM logins
UNION ALL 
SELECT dateadd(day,1, first_date) AS first_date, last_date
FROM cte 
WHERE first_date < last_date )
SELECT * FROM cte
option(maxrecursion 0)














