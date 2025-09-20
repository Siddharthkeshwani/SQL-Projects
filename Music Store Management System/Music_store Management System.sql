-- MUSIC_STORE

create database Music_store;
use Music_store;

-- 1.Genre
create table Genre(
genre_id int auto_increment primary key,
name varchar(120)
);


-- 2.Media Type
create table MediaType (
media_type_id int auto_increment primary key,
name varchar(120)
);


-- 3.Employee
create table Employee (
employee_id int auto_increment primary key,
first_name varchar(120),
last_name varchar(120),
title varchar(120),
reports_to int,
levels varchar(255),
birthdate date,
hire_date date,
address varchar(255),
city varchar(100),
state varchar(100),
country varchar(100),
postal_code varchar(20),
phone varchar(50),
fax varchar(50),
email varchar(100)
);
-- last row is missing plase add it

-- 4.Customer
create table customer (
customer_id int auto_increment primary key,
first_name varchar(120),
last_name  varchar(120),
company varchar(120),
address varchar(255),
city varchar(100),
state varchar(100),
country varchar(100),
postal_code varchar(20),
phone varchar(50),
fax varchar(50),
email varchar(100),
support_rep_id int,
foreign key (support_rep_id)references Employee(Employee_id)
on delete cascade on update cascade
);

-- 5. Artist
create table Artist (
artist_id int auto_increment primary key,
name varchar(120)
);

-- 6. Album 
create table Album (
album_id int auto_increment primary key,
title varchar(160),
artist_id int,
foreign key(artist_id)references Artist(artist_id)
on delete cascade on update cascade
);

-- 7. Track
create table Track (
track_id int auto_increment primary key,
name varchar(200),
album_id int,
media_type_id int,
genre_id int,
composer varchar(220),
milliseconds int,
bytes int,
unit_price decimal(10,2),
foreign key(album_id)references Album(album_id)
on delete cascade on update cascade,
foreign key(media_type_id)references MediaType(media_type_id)
on delete cascade on update cascade,
foreign key(genre_id)references Genre(genre_id)
on delete cascade on update cascade
); 
LOAD DATA INFILE  'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/track.csv'
INTO TABLE  track
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(track_id, name, album_id, media_type_id, genre_id, composer, milliseconds, bytes, unit_price);

select * from track;

-- 8. Invoice
create table Invoice (
invoice_id int auto_increment primary key,
customer_id int,
invoice_date date,
billing_address varchar(255),
billing_city varchar(100),
billing_state varchar(100),
billing_country varchar(100),
billing_postal_code varchar(20),
totla decimal(10,2),
foreign key(customer_id)references Customer(customer_id)
on delete cascade on update cascade
);

-- 9. InvoicLine
create table  InvoiceLine (
invoice_line_id int auto_increment primary key,
invoice_id int,
track_id int,
unit_price decimal(10,2),
quantity int,
foreign key(invoice_id)references Invoice(invoice_id)
on delete cascade on update cascade,
foreign key(track_id)references Track(track_id)
on delete cascade on update cascade
);


-- 10. Playlist
create table Playlist (
playlist_id int auto_increment primary key,
name varchar(255)
);

-- 11. PlaylistTrack
create table PlaylistTrack (
playlist_id int,
track_id int,
primary key (playlist_id,track_id),
foreign key(playlist_id)references Playlist(playlist_id)
on delete cascade on update cascade,
foreign key(track_id)references Track(track_id)
on delete cascade on update cascade
);
select * from genre;
select * from mediatype;
select * from employee;
select * from customer;
select * from Artist;
select * from album;
select * from track;
select * from invoice;
select * from invoiceline;
select * from playlist;
select * from playlisttrack;

-- 1. Who is the senior most employee based on job title? 
select * from employee
 order by levels desc
 limit 1;
 
 -- 2. Which countries have the most Invoices?
 select * from invoice;
 select billing_country, count(billing_country) as invoice_count from invoice
 group by billing_country
 order by invoice_count desc; 
 
 -- 3. What are the top 3 values of total invoice?
  select billing_country, count(billing_country) as invoice_count from invoice
 group by billing_country
 order by invoice_count desc
 limit 3;
 
 -- 4. Which city has the best customers? 
 -- We would like to throw a promotional Music Festival in the city we made the most money.
 -- Write a query that returns one city that has the highest sum of invoice totals.
 -- Return both the city name & sum of all invoice totals
 
 select * from invoice;
 select billing_city, sum(totla) as total_revenue
 from invoice
 group by billing_city
 order by total_revenue desc;
 
 -- 5. Who is the best customer? 
 -- The customer who has spent the most money will be declared the best customer.
 -- Write a query that returns the person who has spent the most money
 select c.customer_id,c.first_name,c.last_name, sum(i.totla) as total_revenue
 from customer c
 inner join invoice i on c.customer_id = i.customer_id
 group by c.customer_id,c.first_name,c.last_name
 order by total_revenue desc
 limit 1;
 
 -- 6. Write a query to return the email, first name, last name, & Genre of all Rock Music listeners. 
 -- Return your list ordered alphabetically by email starting with A
 select distinct 
 c.email,c.first_name,c.last_name,g.name
 from customer c
 inner join invoice i on c.customer_id = i.customer_id
 inner join invoiceline il on i.invoice_id = il.invoice_id
 inner join track t on il.track_id = t.track_id
 inner join genre g on t.genre_id = g.genre_id
 where g.name = 'Rock' 
 group by  c.email,c.first_name,c.last_name,g.name
 order by c.email asc;
 -- to find the no. of rows
 select found_rows();
 
 -- 7. Let's invite the artists who have written the most rock music in our dataset.
 -- Write a query that returns the Artist name and total track count of the top 10 rock bands 
 select ar.name as artist_name,count(t.track_id) as total_rock_track_count 
 from track t
 inner join genre g on t.genre_id = g.genre_id
 inner join album a on t.album_id = a.album_id
 inner join artist ar on a.artist_id = ar.artist_id
 where g.name = 'Rock'
 group by ar.name,ar.artist_id
 order by total_rock_track_count desc
 limit 10;
 
 select * from artist;
 
 -- 8. Return all the track names that have a song length longer than the average song length.-
 -- Return the Name and Milliseconds for each track. 
 -- Order by the song length, with the longest songs listed first
 select name, milliseconds
 from track
 where milliseconds > (select avg(milliseconds) from track)
group by name , milliseconds
 order by milliseconds desc;
 
 -- 9. Find how much amount is spent by each customer on artists? 
 -- Write a query to return customer name, artist name and total spent 
select c.first_name,c.last_name, ar.name as artist_name, sum(il.quantity * il.unit_price) as total_spent
from customer c
inner join invoice i on c.customer_id = i.customer_id
inner join invoiceline il on i.invoice_id = il.invoice_id
inner join track t on il.track_id = t.track_id
inner join  album al on t.album_id = al.album_id
inner join artist ar on al.artist_id = ar.artist_id
group by c.first_name,c.last_name,artist_name
order by artist_name,total_spent desc;

-- 10. We want to find out the most popular music Genre for each country.
-- We determine the most popular genre as the genre with the highest amount of purchases.
-- Write a query that returns each country along with the top Genre. For countries where the maximum number of purchases is shared,
-- return all Genres
select country, genre_name, purchase_count
from (select 
c.country,g.name as genre_name,COUNT(*) as purchase_count,
rank() over (partition by c.country order by COUNT(*) desc) as genre_rank
from Customer c
inner join Invoice i on c.customer_id = i.customer_id
inner join InvoiceLine il on i.invoice_id = il.invoice_id
inner join Track t on il.track_id = t.track_id
inner join Genre g on t.genre_id = g.genre_id
group by c.country, g.name) ranked_genres
where genre_rank = 1
order by country;

-- 11. Write a query that determines the customer that has spent the most on music for each country.
-- Write a query that returns the country along with the top customer and how much they spent. 
-- For countries where the top amount spent is shared, provide all customers who spent this amount

select country,first_name,last_name, total_spent 
from (select 
c.country,c.first_name,c.last_name, sum(il.unit_price * il.quantity) as total_spent,
Rank() over (partition by c.country order by sum(il.unit_price * il.quantity) desc) as rank_in_country
from customer c
inner join Invoice i on c.customer_id = i.customer_id
inner join InvoiceLine il on i.invoice_id = il.invoice_id
group by c.country,c.customer_id,c.first_name,c.last_name
) ranked
where rank_in_country = 1
order by country;



