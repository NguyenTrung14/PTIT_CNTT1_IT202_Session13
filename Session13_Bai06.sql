drop database if exists ss13_ex6;
create database ss13_ex6;
use ss13_ex6;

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

create table likes(
	like_id int auto_increment,
    user_id int not null,
    post_id int not null,
    liked_at datetime,
    primary key(like_id, user_id, post_id),
    foreign key (user_id) references users(user_id)
    on update cascade
    on delete cascade,
    foreign key (post_id) references posts(post_id)
    on update cascade
    on delete cascade
    
)engine=InnoDB;

create table post_history(
	history_id int auto_increment,
    post_id int not null,
    old_content text,
    new_content text,
    changed_at datetime,
    changed_by_user_id int,
    primary key(history_id, post_id),
    foreign key (post_id) references posts(post_id)
    on update cascade
    on delete cascade
    
)engine=InnoDB;

create table friendships(
  follower_id int not null,
  followee_id int not null,
  status enum('pending','accepted') default 'accepted',
  created_at datetime default current_timestamp,
  primary key (follower_id, followee_id),
  foreign key (follower_id) references users(user_id)
    on update cascade
    on delete cascade,
  foreign key (followee_id) references users(user_id)
    on update cascade
    on delete cascade
) engine=InnoDB;
    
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


insert into likes (user_id, post_id, liked_at)
values (2, 1, '2025-01-10 11:00:00'),
(3, 1, '2025-01-10 13:00:00'),
(1, 3, '2025-01-11 10:00:00'),
(3, 4, '2025-01-12 16:00:00');

delimiter $$ 
drop trigger if exists likes_after_insert $$
create trigger likes_after_insert
after insert on likes
for each row
begin
  update posts set like_count = like_count + 1 where post_id = new.post_id;
end $$

drop trigger if exists likes_after_delete $$
create trigger likes_after_delete
after delete on likes
for each row
begin
  update posts set like_count = if(like_count > 0, like_count - 1, 0) where post_id = old.post_id;
end $$
delimiter ;
	
insert into likes (user_id, post_id, liked_at) 
values (2, 1, '2025-01-10 11:00:00'),
(3, 1, '2025-01-10 13:00:00'),
(1, 3, '2025-01-11 10:00:00'),
(3, 4, '2025-01-12 16:00:00');

create or replace view user_statistics as
select u.user_id, u.username, u.post_count, coalesce(sum(p.like_count), 0) as total_likes
from users u
left join posts p on p.user_id = u.user_id
group by u.user_id, u.username, u.post_count;

insert into likes (user_id, post_id, liked_at) values (2, 4, now());

select * from posts where post_id = 4;
select * from user_statistics;

delete from likes where user_id = 2 and post_id = 4;

select * from posts where post_id = 4;
select * from user_statistics;


delimiter $$
drop trigger if exists likes_before_insert $$
create trigger likes_before_insert
before insert on likes
for each row
begin
  declare v_post_owner int;
  select p.user_id into v_post_owner from posts p where p.post_id = new.post_id
  limit 1;
  if v_post_owner is null then
    signal sqlstate '45000'
      set message_text = 'post khong ton tai';
  end if;
  if new.user_id = v_post_owner then
    signal sqlstate '45000'
      set message_text = 'khong duoc like bai dang cua chinh minh';
  end if;
end $$

drop trigger if exists likes_after_insert $$
create trigger likes_after_insert
after insert on likes
for each row
begin
  update posts set like_count = like_count + 1 where post_id = new.post_id;
end $$

drop trigger if exists likes_after_delete $$
create trigger likes_after_delete
after delete on likes
for each row
begin
  update posts set like_count = if(like_count > 0, like_count - 1, 0) where post_id = old.post_id;
end $$

drop trigger if exists likes_after_update $$
create trigger likes_after_update
after update on likes
for each row
begin
  if old.post_id <> new.post_id then
    update posts set like_count = if(like_count > 0, like_count - 1, 0) where post_id = old.post_id;
    update posts set like_count = like_count + 1 where post_id = new.post_id;
  end if;
end $$
delimiter ;

insert into likes (user_id, post_id, liked_at) values (2, 1, now());
select * from posts where post_id = 1;
select * from user_statistics;

select * from likes;
update likes
set post_id = 4
where user_id = 2 and post_id = 1;
select * from posts where post_id in (1, 4);
select * from user_statistics;

delete from likes where user_id = 2 and post_id = 4;
select * from posts where post_id = 4;
select * from user_statistics;

select * from posts order by post_id;
select * from user_statistics order by user_id;


delimiter $$
drop trigger if exists posts_before_update_history $$
create trigger posts_before_update_history
before update on posts
for each row
begin
  if not (old.content <=> new.content) then
    insert into post_history (post_id, old_content, new_content, changed_at, changed_by_user_id)
    values (old.post_id, old.content, new.content, now(), old.user_id);
  end if;
end $$

drop trigger if exists posts_after_delete_log $$
create trigger posts_after_delete_log
after delete on posts
for each row
begin
  insert into post_history (post_id, old_content, new_content, changed_at, changed_by_user_id)
  values (old.post_id, old.content, null, now(), old.user_id);
end $$
delimiter ;

update posts set content = 'Hello world from Alice! (edited)' where post_id = 1;
update posts set content = 'Bob first post (updated content)' where post_id = 3;

select * from post_history order by history_id;


delimiter $$
drop trigger if exists friendships_after_insert $$
create trigger friendships_after_insert
after insert on friendships
for each row
begin
  if new.status = 'accepted' then
    update users
    set follower_count = follower_count + 1
    where user_id = new.followee_id;
  end if;
end $$

drop trigger if exists friendships_after_delete $$
create trigger friendships_after_delete
after delete on friendships
for each row
begin
  if old.status = 'accepted' then
    update users
    set follower_count = if(follower_count > 0, follower_count - 1, 0)
    where user_id = old.followee_id;
  end if;
end $$

drop trigger if exists friendships_after_update $$
create trigger friendships_after_update
after update on friendships
for each row
begin
  if old.status <> 'accepted' and new.status = 'accepted' then
    update users set follower_count = follower_count + 1 where user_id = new.followee_id;
  end if;
  if old.status = 'accepted' and new.status <> 'accepted' then
    update users set follower_count = if(follower_count > 0, follower_count - 1, 0) where user_id = new.followee_id;
  end if;
end $$
delimiter ;

delimiter $$

drop procedure if exists follow_user $$
create procedure follow_user(in p_follower_id int, in p_followee_id int, in p_status enum('pending','accepted'))
begin
  declare v_exists int default 0;
  if p_follower_id = p_followee_id then
    signal sqlstate '45000'
      set message_text = 'khong duoc tu follow chinh minh';
  end if;

  if not exists (select 1 from users where user_id = p_follower_id) then
    signal sqlstate '45000'
      set message_text = 'follower_id khong ton tai';
  end if;

  if not exists (select 1 from users where user_id = p_followee_id) then
    signal sqlstate '45000'
      set message_text = 'followee_id khong ton tai';
  end if;

  select count(*) into v_exists from friendships where follower_id = p_follower_id and followee_id = p_followee_id;
  if v_exists = 0 then
    insert into friendships (follower_id, followee_id, status)
    values (p_follower_id, p_followee_id, p_status);
  else
    update friendships set status = p_status where follower_id = p_follower_id and followee_id = p_followee_id;
  end if;
end $$

drop procedure if exists unfollow_user $$
create procedure unfollow_user(in p_follower_id int, in p_followee_id int)
begin
  delete from friendships where follower_id = p_follower_id and followee_id = p_followee_id;
end $$
delimiter ;

update users u
set follower_count = (
  select count(*) from friendships f where f.followee_id = u.user_id and f.status = 'accepted'
);

call follow_user(2, 1, 'accepted');
call follow_user(3, 1, 'accepted');
call follow_user(1, 3, 'pending');

select * from users order by user_id;
select * from friendships order by followee_id, follower_id;

call follow_user(1, 3, 'accepted');
select * from users order by user_id;
select * from user_profile order by user_id;

call unfollow_user(2, 1);
select * from users order by user_id;
select * from user_profile order by user_id;