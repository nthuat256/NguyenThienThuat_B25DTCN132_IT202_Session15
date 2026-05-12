create database ss15;
use ss15;

create table students(
	student_id varchar(5) primary key,
    full_name varchar(50) not null,
    total_debt decimal(10,2) default 0
);

create table subjects(
	subject_id varchar(5) primary key,
    subject_name varchar(50) not null,
	credits int check (credits >0)
);

create table grades(
	student_id varchar(5),
    subject_id varchar(5),
    primary key(student_id,subject_id),
    score decimal(10,2) check(score between 0 and 10),
    foreign key (student_id) references students(student_id),
	foreign key (subject_id) references subjects(subject_id)
);

create table grade_log(
	log_id int primary key auto_increment,
    student_id  varchar(5) ,
    foreign key (student_id) references students(student_id),
    old_score decimal(4,2),
    new_score decimal(4,2),
    change_date datetime default current_timestamp
);

-- 1
delimiter $$

create trigger tg_check_score
before insert on grades
for each row
begin
    if new.score < 0 then
		set new.score = 0;
	end if;

    if new.score > 10 then
		set new.score = 10;
	end if;
end $$

delimiter ;
-- 2 
start transaction;
insert into students(student_id, full_name)
values ('SV02', 'HaBichNgoc');
update students
set total_debt = 5000000
where student_id = 'SV02';
commit;
-- 3
delimiter $$

create trigger tg_log_grade_update
before insert on grades
for each row
begin
	insert into grade_log(student_id,old_score,new_score,change_date)
    value (old.student_id,old.score,new.score,now());
end$$

delimiter ;
