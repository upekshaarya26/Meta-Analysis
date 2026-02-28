  TASK 1- Are there any tables with duplicate or missing null values? If so,
             how would you handle them?

    SELECT
    'users' AS table_name,
    COUNT(*) AS total_rows,
    SUM(username IS NULL) AS null_username,
    SUM(created_at IS NULL) AS null_created_at
	FROM users;
    
    --Null audit: photos table--
    select
   'photos' as table_name,
	count(*) as total_rows,
    sum(image_url is null) as null_iamge_url,
    sum(user_id is null) as null_user_id
    from photos;
    
    Null-audit :comments table--
    select
    'comments' as table_name,
    count(*) as total_rows,
    sum(comment_text is null) as null_comment_text,
    sum(user_id is null) as null_user_id,
    sum(photo_id is null) as null_photo_id
    from comments;
    --null audit : follows table--
    select
    'follows' as table_name,
    count(*) as total_rows,
    sum(follower_id is null) as null_follower_id,
    sum(followee_id is null) as null_followee_id
    from follows;
 --null audit :like table--
    select
    'likes' as table_name,
    count(*) as total_rows,
    sum(user_id is null) as null_user_id,
    sum(photo_id is null) as null_photo_id
    from likes;
    --null audit photo tags--
	select
    'photo_tags' as table_name,
    count(*) as total_rows,
    sum(photo_id is null) as null_photo_id,
    sum(tag_id is null) as null_tag_id
    from photo_tags;
    --null audit: tags table--
     select
     'tags' as table_name,
     count(*) as total_rows,
     sum(id is null) as null_id,
     sum(tag_name is null) as null_tag_name
     from tags;
   
TASK 2-What is the distribution of user activity levels (e.g., number of
        posts, likes, comments) across the user base?
        
    SELECT
    u.id AS user_id,u.username, COUNT(DISTINCT p.id) AS total_posts,
    COUNT(DISTINCT l.photo_id) AS total_likes,COUNT(DISTINCT c.id) AS total_comments,
      (  COUNT(DISTINCT p.id)+ COUNT(DISTINCT l.photo_id)+ COUNT(DISTINCT c.id)) AS total_activity
     FROM users u
   LEFT JOIN photos p ON u.id = p.user_id
   LEFT JOIN likes l ON u.id = l.user_id
   LEFT JOIN comments c ON u.id = c.user_id
   GROUP BY u.id,u.username;
 TASK 3-Calculate the average number of tags per post (photo_tags and
         photos tables)
         
    -- Average number of tags per photo using CTE
WITH tag_count_per_photo AS (
    SELECT p.id AS photo_id,COUNT(pt.tag_id) AS tag_count
    FROM photos p
    LEFT JOIN photo_tags pt ON p.id = pt.photo_id
    GROUP BY p.id)
SELECT
    AVG(tag_count) AS avg_tags_per_photo
FROM tag_count_per_photo;



TASK 4-Identify the top users with the highest engagement rates (likes,
      comments) on their posts and rank them.
      
    -- Rank users by engagement (likes + comments received on their photos)
    WITH Total_likes AS (
SELECT u.username , count(l.user_id) AS total_likes FROM users u 
LEFT JOIN likes l ON u.id = l.user_id GROUP BY u.username ),
Total_comments AS (
SELECT u.username , count(c.user_id) AS total_comments FROM users u 
LEFT JOIN comments c ON u.id = c.user_id 
GROUP BY u.username )
SELECT l.username , l.total_likes , c.total_comments ,(l.total_likes + c.total_comments) as engagement_rate,
DENSE_RANK() OVER (ORDER BY (l.total_likes + c.total_comments) DESC) AS engagement_rate_rank 
FROM Total_likes l 
JOIN Total_comments c ON l.username = c.username LIMIT 10;


TASK 5.Which users have the highest number of followers and followings?

with cte1 as ( select followee_id, count(follower_id) as followers_count from follows group by followee_id),
cte2 as  (select follower_id, count(followee_id) as followings_count from follows group by follower_id)
select  u.id, u.username,
 coalesce(cte1.followers_count,0)as followers_count,
 coalesce(cte2.followings_count,0) as followings_count
 from users u
 left join cte1 on u.id=cte1.followee_id
 left join cte2 on u.id=cte2.follower_id 
 order by followers_count desc, followings_count desc;
 
  TASK 6.Calculate the average engagement rate (likes, comments) per post
        for each user.
        SELECT u.id as user_id,u.username,
COALESCE(p.num_posts, 0) AS num_posts,COALESCE(l.num_likes, 0) AS num_likes,
COALESCE(c.num_comments, 0) AS num_comments,CASE WHEN COALESCE(p.num_posts, 0) = 0 THEN 0
ELSE (COALESCE(l.num_likes, 0) + COALESCE(c.num_comments, 0)) / COALESCE(p.num_posts, 0)
END AS avg_engagement_rate FROM users u
LEFT JOIN (SELECT user_id, COUNT(*) AS num_posts FROM photos GROUP BY user_id) p ON u.id = p.user_id
LEFT JOIN (SELECT user_id, COUNT(*) AS num_likes FROM likes GROUP BY user_id) l ON u.id = l.user_id
LEFT JOIN (SELECT user_id, COUNT(*) AS num_comments FROM comments GROUP BY user_id) c ON u.id = c.user_id
	ORDER BY avg_engagement_rate DESC;
    
    
 TASK 7.Get the list of users who have never liked any post (users and likes tables)-
 
   SELECT
    u.id AS user_id,
    u.username
    FROM users u
    LEFT JOIN likes l
    ON u.id = l.user_id
     WHERE l.user_id IS NULL;
TASK 8.How can you leverage user-generated content (posts, hashtags,
	  photo tags) to create more personalized and engaging ad
      campaigns?

SELECT
    t.tag_name,
    COUNT(l.photo_id) + COUNT(c.id) AS total_engagement
FROM tags t
JOIN photo_tags pt ON t.id = pt.tag_id
JOIN photos p ON pt.photo_id = p.id
LEFT JOIN likes l ON p.id = l.photo_id
LEFT JOIN comments c ON p.id = c.photo_id
GROUP BY t.tag_name
ORDER BY total_engagement DESC;
  

 TASK 9.Correlation between user activity and content types (tags)
      Rank content types by user engagement (correlation analysis)

WITH content_engagement AS (
    SELECT
        t.tag_name AS content_type,
        COUNT(DISTINCT p.id) AS total_posts,
        COUNT(l.photo_id) AS total_likes,
        COUNT(c.id) AS total_comments,
        COUNT(l.photo_id) + COUNT(c.id) AS total_engagement
    FROM photos p
    JOIN photo_tags pt ON p.id = pt.photo_id
    JOIN tags t ON pt.tag_id = t.id
    LEFT JOIN likes l ON p.id = l.photo_id
    LEFT JOIN comments c ON p.id = c.photo_id
    GROUP BY t.tag_name
)
SELECT
    content_type,total_posts,
    total_likes,total_comments, total_engagement,
    DENSE_RANK() OVER (ORDER BY total_engagement DESC) AS engagement_rank
FROM content_engagement
ORDER BY engagement_rank;

TASK 10.Calculate the total number of likes, comments, and photo tags for
       each user.
SELECT 
u.id as id, u.username,
COALESCE(l.total_likes, 0) AS total_likes,
COALESCE(c.total_comments, 0) AS total_comments,
COALESCE(pt.total_photo_tags, 0) AS total_photo_tags
FROM users u
LEFT JOIN (SELECT user_id, COUNT(*) AS total_likes FROM likes GROUP BY user_id) l ON u.id = l.user_id
LEFT JOIN (SELECT user_id, COUNT(*) AS total_comments FROM comments GROUP BY user_id) c ON u.id = c.user_id
LEFT JOIN (SELECT tag_id, COUNT(*) AS total_photo_tags FROM photo_tags GROUP BY tag_id) pt ON u.id = pt.tag_id;
        																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																																															WITH likes_per_user AS (
					
 
       

Task 11.Rank users based on their total engagement (likes, comments, shares) over a month.

   WITH MonthlyEngagement AS (
    SELECT u.id AS user_id, u.username, 
	COALESCE(l.total_likes, 0) AS total_likes, 
	COALESCE(c.total_comments, 0) AS total_comments,
	(COALESCE(l.total_likes, 0) + COALESCE(c.total_comments, 0)) AS total_engagement
    FROM users u
    LEFT JOIN (
        SELECT user_id, COUNT(photo_id) AS total_likes
        FROM likes
        WHERE DATE(created_at) >= '2024-07-01' OR DATE(created_at) <= '2024-07-31'
        GROUP BY user_id) l ON u.id = l.user_id
    LEFT JOIN (
        SELECT user_id, COUNT(id) AS total_comments
        FROM comments
        WHERE DATE(created_at) >= '2024-07-01' OR DATE(created_at) <= '2024-07-31'
        GROUP BY user_id) c ON u.id = c.user_id)
SELECT user_id, username, total_likes, total_comments, total_engagement, RANK() OVER (ORDER BY total_engagement DESC)
AS engagement_rank
FROM MonthlyEngagement
ORDER BY engagement_rank;

TASK 12.Retrieve the hashtags that have been used in posts with the
		highest average number of likes. Use a CTE to calculate the
		average likes for each hashtag first.

     WITH avg_likes_per_hashtag AS (
     SELECT
        tg.tag_name AS hashtag,
        COUNT(lk.photo_id) / COUNT(DISTINCT ph.id) AS avg_likes
    FROM tags tg
    JOIN photo_tags ptg ON tg.id = ptg.tag_id
    JOIN photos ph ON ptg.photo_id = ph.id
    LEFT JOIN likes lk ON ph.id = lk.photo_id
    GROUP BY tg.tag_name
      )
         SELECT
    hashtag,
    avg_likes
       FROM avg_likes_per_hashtag
      ORDER BY avg_likes DESC
        LIMIT 5;


 TASK 13.Users who followed back after being followed

SELECT
    f1.follower_id AS user_id,
    f1.followee_id AS followed_user,
    f1.created_at AS follow_back_time
FROM follows f1
JOIN follows f2
    ON f1.follower_id = f2.followee_id
   AND f1.followee_id = f2.follower_id
WHERE f1.created_at > f2.created_at;


         ----Subjective questions answers----(question no 7,8,9 in the document file)
    TASK 1. Based on user engagement and activity levels, which users would
           you consider the most loyal or valuable

        WITH TotalLikes AS (
    SELECT u.id, COUNT(distinct l.photo_id) AS total_likes
    FROM users u
    LEFT JOIN likes l ON u.id = l.user_id
    GROUP BY u.id),
    TotalComments AS (
    SELECT u.id, COUNT(distinct c.photo_id) AS total_comments
    FROM users u
    LEFT JOIN comments c ON u.id = c.user_id
    GROUP BY u.id),
PhotosPosted AS (
    SELECT user_id, COUNT(id) AS total_photos_posted
    FROM photos
    GROUP BY user_id),
Followers AS (
    SELECT followee_id AS user_id, COUNT(follower_id) AS total_followers
    FROM follows
    GROUP BY followee_id),
UniqueTags AS (
    SELECT p.user_id, COUNT(DISTINCT pt.tag_id) AS unique_tags_used
    FROM photos p
    LEFT JOIN photo_tags pt ON p.id = pt.photo_id
    GROUP BY p.user_id)
SELECT u.id AS user_id, u.username,
    COALESCE(tl.total_likes, 0) AS total_likes,
    COALESCE(tc.total_comments, 0) AS total_comments,
    COALESCE(pp.total_photos_posted, 0) AS total_photos_posted,
    COALESCE(f.total_followers, 0) AS total_followers,
    COALESCE(ut.unique_tags_used, 0) AS unique_tags_used,
    (COALESCE(tl.total_likes, 0) + COALESCE(tc.total_comments, 0)) AS total_engagement
FROM users u
LEFT JOIN TotalLikes tl ON u.id = tl.id
LEFT JOIN TotalComments tc ON u.id = tc.id
LEFT JOIN PhotosPosted pp ON u.id = pp.user_id
LEFT JOIN Followers f ON u.id = f.user_id
LEFT JOIN UniqueTags ut ON u.id = ut.user_id
group by u.id 
having total_photos_posted >0
ORDER BY total_engagement DESC, total_followers DESC, total_photos_posted DESC
limit 10;
TASK 2.	For inactive users, what strategies would you recommend to re-engage them and
 encourage them to start posting or engaging again?
 WITH user_category AS (
    SELECT 
        u.id,u.username,
        CASE 
            WHEN p.id IS NULL THEN 'Inactive User'
            ELSE 'Active User'
        END AS User_Category
         FROM users u
        LEFT JOIN photos p 
        ON u.id = p.user_id)
        SELECT
       id,
       username
FROM user_category
WHERE User_Category = 'Inactive User';
Task 3. Which hashtags or content topics have the highest engagement rate

 WITH Photo_Engagement AS (
   SELECT
        p.id AS photo_id,
        COUNT(distinct l.photo_id) AS total_likes,
        COUNT(DISTINCT c.id) AS total_comments,
        COUNT(distinct l.photo_id) + COUNT(DISTINCT c.user_id) AS total_engagement
    FROM photos p
    LEFT JOIN likes l ON p.user_id = l.user_id
    LEFT JOIN comments c ON p.user_id = c.user_id
    GROUP BY p.id),
Hashtag_Engagement AS (
    SELECT
        t.id AS tag_id,
        t.tag_name,
        count(pe.total_engagement) AS total_engagement,
        COUNT(DISTINCT pt.photo_id) AS total_photos,
        (count(pe.total_engagement) / COUNT(DISTINCT pt.photo_id) )AS engagement_rate
    FROM tags t
    JOIN photo_tags pt ON t.id = pt.tag_id
    JOIN Photo_Engagement pe ON pt.photo_id = pe.photo_id
    GROUP BY t.id, t.tag_name)
SELECT tag_name, total_photos, total_engagement, engagement_rate
FROM Hashtag_Engagement
ORDER BY total_engagement DESC
limit 10;


TASK 4.Are there any patterns or trends in user engagement based on
       demographics (age, location, gender) or posting times? How can
       these insights inform targeted marketing campaigns?

SELECT
    HOUR(c.created_at) AS posting_hour,
    DAYOFWEEK(c.created_at) AS posting_day,
    COUNT(DISTINCT p.id) AS photos_count,
    COUNT(DISTINCT l.photo_id) AS likes_count,
    COUNT(DISTINCT c.id) AS comments_count
FROM photos p
LEFT JOIN likes l
    ON p.id = l.photo_id
LEFT JOIN comments c
    ON p.id = c.photo_id
GROUP BY
    posting_hour,
    posting_day
ORDER BY
    comments_count DESC,
    likes_count DESC;
    
    TASK 5.Based on follower counts and engagement rates, which users
      would be ideal candidates for influencer marketing campaigns?
      How would you approach and collaborate with these influencers?
      
    WITH likes_summary AS (
    SELECT
        l.user_id,
        COUNT(DISTINCT l.photo_id) AS likes_cnt
    FROM likes l
    GROUP BY l.user_id
),
comments_summary AS (
    SELECT
        c.user_id,
        COUNT(DISTINCT c.photo_id) AS comments_cnt
    FROM comments c
    GROUP BY c.user_id
),
posts_summary AS (
    SELECT
        p.user_id,
        COUNT(p.id) AS posts_cnt
    FROM photos p
    GROUP BY p.user_id
),
followers_summary AS (
    SELECT
        fl.followee_id AS user_id,
        COUNT(fl.follower_id) AS followers_cnt
    FROM follows fl
    GROUP BY fl.followee_id
)
SELECT
    u.id AS user_id,
    u.username,
   COALESCE(l.likes_cnt, 0) AS total_likes,
    COALESCE(c.comments_cnt, 0) AS total_comments,
    COALESCE(p.posts_cnt, 0) AS total_photos_posted,
    COALESCE(f.followers_cnt, 0) AS total_followers,
    (COALESCE(l.likes_cnt, 0) + COALESCE(c.comments_cnt, 0)) 
        / COALESCE(p.posts_cnt, 0) AS engagement_rate
FROM users u
LEFT JOIN posts_summary p
    ON u.id = p.user_id
LEFT JOIN likes_summary l
    ON u.id = l.user_id
LEFT JOIN comments_summary c
    ON u.id = c.user_id
LEFT JOIN followers_summary f
    ON u.id = f.user_id
WHERE p.posts_cnt > 0
ORDER BY
    engagement_rate DESC,
    total_followers DESC,
    total_photos_posted DESC
LIMIT 10;

TASK 6.Based on user behavior and engagement data, how would you
       segment the user base for targeted marketing campaigns or
       personalized recommendations----

       WITH user_activity AS (
       SELECT
        u.id AS user_id,
        u.username,
        COUNT(DISTINCT p.id) AS posts_count,
        COUNT(DISTINCT l.photo_id) AS likes_count,
        COUNT(DISTINCT c.id) AS comments_count,
        YEAR(u.created_at) AS join_year
    FROM users u
    LEFT JOIN photos p
        ON u.id = p.user_id
    LEFT JOIN likes l
        ON u.id = l.user_id
    LEFT JOIN comments c
        ON u.id = c.user_id
    GROUP BY u.id, u.username, YEAR(u.created_at)
)

SELECT
    user_id,
    username,
    posts_count AS total_posts,
    (likes_count + comments_count) AS total_engagement,

    CASE
        WHEN (likes_count + comments_count) >= 150 THEN 'High Engagement User'
        WHEN (likes_count + comments_count) >= 100 THEN 'Medium Engagement User'
        ELSE 'Low Engagement User'
    END AS engagement_segment,

    CASE
        WHEN join_year >= 2017 THEN 'Recently Joined'
        ELSE 'Early Adopter'
    END AS account_type

FROM user_activity
WHERE posts_count > 0
ORDER BY
    total_engagement DESC,
    posts_count DESC;
    
 Task 10. Assuming there's a "User_Interactions" table tracking user engagements, 
         -- how can you update the "Engagement_Type" column to change all instances of
		-- "Like" to "Heart" to align with Instagram's terminology--
        
        CREATE TABLE User_Interactions(
	id INT AUTO_INCREMENT UNIQUE PRIMARY KEY,
	username VARCHAR(250) NOT NULL,
	Engagement_Type varchar(250) not null);

INSERT INTO User_Interactions (username,Engagement_Type ) VALUES 
('Kenton_Kirlin', 'Like'),
 ('Andre_Purdy85', 'Comments'), 
 ('Harley_Lind18', 'Comments'),
 ('Arely_Bogan63', 'Comments'), 
 ('Aniya_Hackett', 'Like'), 
 ('Travon.Waters', 'Like'), 
 ('Kasandra_Homenick', 'Comments'), 
 ('Tabitha_Schamberger11', 'Comments'),
 ('Gus93', 'Like'), 
 ('Presley_McClure', 'Comments'), 
 ('Justina.Gaylord27', 'Like'), 
 ('Dereck65', 'Comments'), 
 ('Alexandro35', 'Comments'), 
 ('Jaclyn81', 'Comments'), 
 ('Billy52', 'Like'), 
 ('Annalise.McKenzie16', 'Comments'), 
 ('Norbert_Carroll35', 'Like'), 
 ('Odessa2', 'Comments'), 
 ('Hailee26', 'Comments'), 
 ('Delpha.Kihn', 'Like'), 
 ('Rocio33', 'Like'), 
 ('Kenneth64', 'Like'), 
 ('Eveline95', 'Like'),
 ('Maxwell.Halvorson', 'Like'), 
 ('Tierra.Trantow', 'Like'),
 ('Josianne.Friesen', 'Like'), 
 ('Darwin29', 'Like'), 
 ('Dario77', 'Like'),
 ('Jaime53', 'Comments'),
 ('Kaley9', 'Comments'), 
 ('Aiyana_Hoeger', 'Like'), 
 ('Irwin.Larson', 'Like'), 
 ('Yvette.Gottlieb91', 'Comments'), 
 ('Pearl7', 'Like'), 
 ('Lennie_Hartmann40', 'Comments'), 
 ('Ollie_Ledner37', 'Like'), 
 ('Yazmin_Mills95', 'Comments'), 
 ('Jordyn.Jacobson2', 'Like'), 
 ('Kelsi26', 'Like'), 
 ('Rafael.Hickle2', 'Comments'), 
 ('Mckenna17', 'Like'), 
 ('Maya.Farrell', 'Comments'), 
 ('Janet.Armstrong', 'Like'), 
 ('Seth46', 'Comments'), 
 ('David.Osinski47', 'Like'), 
 ('Malinda_Streich', 'Comments'), 
 ('Harrison.Beatty50', 'Like'), 
 ('Granville_Kutch', 'Comments'), 
 ('Morgan.Kassulke', 'Like'), 
 ('Gerard79', 'Comments'), 
 ('Mariano_Koch3', 'Comments'), 
 ('Zack_Kemmer93', 'Like'), 
 ('Linnea59', 'Comments'), 
 ('Duane60', 'Comments'), 
 ('Meggie_Doyle', 'Like'), 
 ('Peter.Stehr0', 'Comments'), 
 ('Julien_Schmidt', 'Like'), 
 ('Aurelie71', 'Comments'), 
 ('Cesar93', 'Comments'), 
 ('Sam52', 'Like'), 
 ('Jayson65', 'Comments'), 
 ('Ressie_Stanton46', 'Like'), 
 ('Elenor88', 'Comments'), 
 ('Florence99', 'Like'), 
 ('Adelle96', 'Comments'), 
 ('Mike.Auer39', 'Comments'), 
 ('Emilio_Bernier52', 'Like'), 
 ('Franco_Keebler64', 'Comments'), 
 ('Karley_Bosco', 'Like'), 
 ('Erick5', 'Comments'), 
 ('Nia_Haag', 'Like'), 
 ('Kathryn80', 'Comments'), 
 ('Jaylan.Lakin', 'Like'), 
 ('Hulda.Macejkovic', 'Comments'), 
 ('Leslie67', 'Comments'), 
 ('Janelle.Nikolaus81', 'Like'), 
 ('Donald.Fritsch', 'Comments'), 
 ('Colten.Harris76', 'Like'), 
 ('Katarina.Dibbert', 'Comments'), 
 ('Darby_Herzog', 'Comments'), 
 ('Esther.Zulauf61', 'Like'), 
 ('Aracely.Johnston98', 'Comments'), 
 ('Bartholome.Bernhard', 'Comments'), 
 ('Alysa22', 'Comments'), 
 ('Milford_Gleichner42', 'Like'), 
 ('Delfina_VonRueden68', 'Comments'), 
 ('Rick29', 'Like'), 
 ('Clint27', 'Comments'), 
 ('Jessyca_West', 'Comments'), 
 ('Esmeralda.Mraz57', 'Like'), 
 ('Bethany20', 'Comments'), 
 ('Frederik_Rice', 'Comments'), 
 ('Willie_Leuschke', 'Like'), 
 ('Damon35', 'Comments'), 
 ('Nicole71', 'Comments'), 
 ('Keenan.Schamberger60', 'Like'), 
 ('Tomas.Beatty93', 'Comments'), 
 ('Imani_Nicolas17', 'Like'), 
 ('Alek_Watsica', 'Comments'), 
 ('Javonte83', 'Like');
 
 SET SQL_SAFE_UPDATES = 0;
 update  User_Interactions 
 set  Engagement_Type = "Heart" 
 where Engagement_Type= "Like";
 
  select * from User_Interactions; 
 






    