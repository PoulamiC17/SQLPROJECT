CREATE table activity
(
user_id varchar(20),
event_name varchar(20),
event_date date,
country varchar(20)
);
delete from activity;
insert into activity values (1,'app-installed','2022-01-01','India')
,(1,'app-purchase','2022-01-02','India')
,(2,'app-installed','2022-01-01','USA')
,(3,'app-installed','2022-01-01','USA')
,(3,'app-purchase','2022-01-03','USA')
,(4,'app-installed','2022-01-03','India')
,(4,'app-purchase','2022-01-03','India')
,(5,'app-installed','2022-01-03','SL')
,(5,'app-purchase','2022-01-03','SL')
,(6,'app-installed','2022-01-04','Pakistan')
,(6,'app-purchase','2022-01-04','Pakistan');


SELECT * From activity

-----Find total active users each day
--event date      total active users
--2022-01-01     3
--2022-01-02     1
--2022-01-03     3
--2022-01-04     1


Select event_date, count(distinct user_id)
FROM activity
group by event_date

-----find total active users each week
--- week_number     total_active_users
---1                3
---2                5

SELECT DATEPART(week, event_date) AS week_number, Count(distinct user_id)
FROM activity
GROUP BY DATEPART(week, event_date)


----- date wise total number of users who made the purchase same day they installed the app
---- event_date              no_of_users_same_day_purchase
----2022-01-01               0
----2022-01-02               0
----2022-01-03               2
----2022-01-04               1


----SELECT event_date, count(user_id) as no_of_users_same_day_purchase
--from (SELECT user_id, event_date, COUNT(distinct event_name) AS no_of_events
--from activity
--group by user_id, event_date
--having count(distinct event_name) = 2 ) AS a
--GROUP BY event_date

Select event_date, Count(new_user) as no_of_users
from (select event_date, user_id, case when count(distinct event_name) = 2 then user_id else null end as new_user from activity
GROUP BY user_id,event_date) as a
GROUP BY event_date


----percentage of paid users in India, USA, and other country should be tagged as others 
----country           percentage_of_users
----India             40
----USA               20
----others            40

with cte as (Select case when country IN ('India', 'USA') then country else 'others' end as new_country, COUNT(distinct user_id) as user_count from activity
where event_name = 'app-purchase' 
group by case when country IN ('India', 'USA') then country else 'others' end),
total as (select SUM(user_count) as total_users from cte)
SELECT new_country, user_count*1.0/total_users *100 AS percentage_of_users
FROM cte, total

-----Among all the users who installed the app on a given day, how many did in app purchased on the very next day-- day wise result
-----event_date        count_users
--2022-01-01           0
--2022-01-02           1
--2022-01-03           0
--2022-01-04           0


with cte as (select *, lag(event_name,1) over (partition by user_id ORDER BY event_date) as prev_event_name,
lag(event_date,1) over (partition by user_id order by event_date) as prev_event_date
from activity)
select * from cte
where event_name = 'app-purchase' AND prev_event_name = 'app-installed' AND DATEDIFF(day, event_date, prev_event_date) = 1

