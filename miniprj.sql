DROP DATABASE IF EXISTS `Mini11`;

CREATE DATABASE Mini11;
USE Mini11;

-- 1. USERS
CREATE TABLE Users (
    user_id 	INT 			AUTO_INCREMENT 		PRIMARY KEY,
    username 	VARCHAR(50) 	NOT NULL 			UNIQUE,
    `password` 	VARCHAR(255) 	NOT NULL,
    email 		VARCHAR(100) 	NOT NULL 			UNIQUE,
    created_at 	DATETIME		DEFAULT CURRENT_TIMESTAMP
);

-- 2. POSTS
CREATE TABLE Posts (
    post_id 	INT 			AUTO_INCREMENT 		PRIMARY KEY,
    user_id 	INT,
    content 	TEXT 			NOT NULL,
    created_at 	DATETIME		DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT Fk_User_Post
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
	ON DELETE CASCADE
);

-- 3. COMMENTS
CREATE TABLE Comments (
    comment_id 	INT 			AUTO_INCREMENT 		PRIMARY KEY,
    post_id 	INT,
    user_id 	INT,
    content 	TEXT 			NOT NULL,
    created_at 	DATETIME 		DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT Fk_Post_Comment
    FOREIGN KEY (post_id) REFERENCES Posts(post_id)
	ON DELETE CASCADE,
    CONSTRAINT Fk_User_Comment
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
        ON DELETE CASCADE
);

-- 4. FRIENDS
CREATE TABLE Friends (
    user_id 	INT,
    friend_id 	INT,
    `status` 		VARCHAR(20),
    
    PRIMARY KEY (user_id, friend_id),
    
    CONSTRAINT Fk_User_Friend
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
	ON DELETE CASCADE,
	CONSTRAINT Fk__Friend_Friend
    FOREIGN KEY (friend_id) REFERENCES Users(user_id)
	ON DELETE CASCADE,
        
    CHECK (`status` IN ('pending','accepted')),
    CHECK (user_id <> friend_id)
);

-- 5. LIKES
CREATE TABLE Likes (
    user_id 	INT,
    post_id 	INT,
    
    PRIMARY KEY (user_id, post_id),
    
    CONSTRAINT Fk_User_Like
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
	ON DELETE CASCADE,
    CONSTRAINT Fk_Post_Like
    FOREIGN KEY (post_id) REFERENCES Posts(post_id)
	ON DELETE CASCADE
);

INSERT INTO Users (username, password, email) VALUES
	('alice', 'hashed_pw1', 'alice@gmail.com'),
	('bob', 'hashed_pw2', 'bob@gmail.com'),
	('charlie', 'hashed_pw3', 'charlie@gmail.com'),
	('david', 'hashed_pw4', 'david@gmail.com'),
	('emma', 'hashed_pw5', 'emma@gmail.com'),
	('frank', 'hashed_pw6', 'frank@gmail.com'),
	('grace', 'hashed_pw7', 'grace@gmail.com'),
	('henry', 'hashed_pw8', 'henry@gmail.com'),
	('ivy', 'hashed_pw9', 'ivy@gmail.com'),
	('jack', 'hashed_pw10', 'jack@gmail.com');

INSERT INTO Posts (user_id, content) VALUES
	(1, 'Hello world!'),
	(2, 'Learning SQL is fun 😎'),
	(3, 'Just had coffee ☕'),
	(4, 'Coding all night...'),
	(5, 'Good morning everyone!'),
	(6, 'Database design is hard'),
	(7, 'Watching a movie 🎬'),
	(8, 'Debugging again 😭'),
	(9, 'Weekend vibes ✨'),
	(10, 'Let’s build something cool!');
    
INSERT INTO Comments (post_id, user_id, content) VALUES
	(1, 2, 'Nice post!'),
	(1, 3, 'Welcome!'),
	(2, 1, 'Agree!'),
	(3, 4, 'Coffee is life'),
	(4, 5, 'Same here 😅'),
	(5, 6, 'Good morning!'),
	(6, 7, 'Indeed!'),
	(7, 8, 'What movie?'),
	(8, 9, 'Stay strong 💪'),
	(9, 10, 'Enjoy!');


INSERT INTO Friends (user_id, friend_id, status) VALUES
	(1, 2, 'accepted'),
	(1, 3, 'accepted'),
	(2, 4, 'pending'),
	(3, 5, 'accepted'),
	(4, 6, 'pending'),
	(5, 7, 'accepted'),
	(6, 8, 'accepted'),
	(7, 9, 'pending'),
	(8, 10, 'accepted'),
	(9, 1, 'pending');
    
INSERT INTO Likes (user_id, post_id) VALUES
	(1, 2),
	(2, 1),
	(3, 1),
	(4, 2),
	(5, 3),
	(6, 4),
	(7, 5),
	(8, 6),
	(9, 7),
	(10, 8);
-- 4. 
-- 4.1
-- RE1 01
CREATE VIEW vw_UserInfo AS
SELECT
	user_id,
    username,
    email,
    created_at
FROM Users;

SELECT * FROM vw_UserInfo;

-- REQ 02:
CREATE VIEW  vw_PostStatistics AS
SELECT 
	 P. post_id,
     P. content,
     U. username,
     COUNT(L.user_id) AS `Tổng like`,
     COUNT(C.comment_id) AS `Tổng comment`
	FROM posts P
    LEFT JOIN likes L ON L .post_id = P .post_id
    LEFT JOIN comments C ON C.post_id = P.post_id
    LEFT JOIN users U ON U .user_id = P .user_id
	GROUP BY P. post_id, P. content, U. username;
-- 4.2
-- REG-03

delimiter //

create procedure nw_User (
	in p_username varchar(50),
    in p_password varchar(255),
    in p_email varchar(100),
    out p_message varchar(255)
)
begin
	if exists ( select 1 from users where email = p_email) then
		set p_message = 'Email đã được sử dụng';
	else 
		insert into users(username,password,email)
        values(p_username,p_password,p_email);
        
        set p_message = 'Đăng ký thành công';
	end if;
end //

delimiter ;

-- REQ-04

delimiter //

create procedure nw_Post (
    in p_userid int,
    in p_content text,
    out p_postid int,      
    out p_message varchar(255)
)
begin
    if not exists (select 1 from users where user_id = p_userid) then
        set p_message = 'Người dùng không tồn tại';
        set p_postid = null;
    else 
        insert into posts(user_id, content)
        values(p_userid, p_content);
        
        set p_postid = last_insert_id();
        set p_message = 'Thêm bài viết thành công';
    end if;
end //

delimiter ;

call nw_Post(9, 'xin chào !', @id_moi, @ket_qua);

select @id_moi as ID_Bai_Viet, @ket_qua as Thong_Bao;

-- REQ-05:

delimiter //

create procedure Get_Friend_List (
	in p_userid int,
    in p_limit int,
    in p_offset int
)
begin 
	select u.username,u.email from users u 
	join friends f on (
        (f.user_id = p_userid and u.user_id = f.friend_id)
        or 
        (f.friend_id = p_userid and u.user_id = f.user_id)
    )
    where f.status = 'accepted'
    limit p_limit
    offset p_offset;
end //	

delimiter ;

call Get_Friend_List(1, 5, 0);

-- 5.1
-- REQ-06:

create index idx_post_created_at on Posts(created_at );


 



 