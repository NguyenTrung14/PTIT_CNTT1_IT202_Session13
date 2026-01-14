drop database if exists ss13_ex1;
create database ss13_ex1;
use ss13_ex1;

create table users(
	user_id int auto_increment primary key,
    username varchar(50) unique not null,
    email varchar(100) unique not null,
    created_at date,
    follower_count int default(0),
    post_count int default(0)
    
)engine=InnoDB;

create table posts(
	post_id int auto_increment,
    user_id int not null,
    content text,
    created_at datetime,
    like_count int default(0),
    primary key(post_id, user_id),
    foreign key (user_id) references users(user_id)
    on update cascade
    on delete cascade
    
)engine=InnoDB;


insert into users (username, email, created_at) 
values ('alice', 'alice@example.com', '2025-01-01'),
('bob', 'bob@example.com', '2025-01-02'),
('charlie', 'charlie@example.com', '2025-01-03');


delimiter $$
drop trigger if exists posts_after_insert $$
create trigger posts_after_insert
after insert on posts
for each row
begin 
	update users set post_count= post_count+1 where user_id=new.user_id;
end $$

drop trigger if exists posts_after_delete $$
create trigger posts_after_delete
after delete on posts
for each row
begin
	update users set post_count = if(post_count>0, post_count-1,0) where user_id = old.user_id;
end $$
delimiter ;

insert into posts (user_id, content, created_at) 
values (1, 'Hello world from Alice!', '2025-01-10 10:00:00'),
(1, 'Second post by Alice', '2025-01-10 12:00:00'),
(2, 'Bob first post', '2025-01-11 09:00:00'),
(3, 'Charlie sharing thoughts', '2025-01-12 15:00:00');

select * from users;

delete from posts where post_id = 2;

select * from users;
