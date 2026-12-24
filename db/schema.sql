create extension if not exists btree_gist;

create table license_category (
    license_category_id bigint generated always as identity primary key,
    code                text not null,
    title               text not null,
    min_hours           integer not null,

    constraint uq_license_category_code unique (code),
    constraint ck_license_category_hours check (min_hours > 0)
);

create table student (
    student_id          bigint generated always as identity primary key,
    license_category_id bigint not null,
    full_name           text not null,
    phone               text not null,
    birth_date          date not null,
    enrolled_date       date not null default current_date,

    constraint uq_student_phone unique (phone),
    constraint ck_student_phone check (phone ~ '^\+7[0-9]{10}$'),
    constraint fk_student_license_category
        foreign key (license_category_id) references license_category (license_category_id)
        on delete restrict on update cascade
);

create table instructor (
    instructor_id       bigint generated always as identity primary key,
    license_category_id bigint not null,
    full_name           text not null,
    phone               text not null,
    hourly_rate         numeric(12, 2) not null,
    is_active           boolean not null default true,

    constraint uq_instructor_phone unique (phone),
    constraint ck_instructor_phone check (phone ~ '^\+7[0-9]{10}$'),
    constraint ck_instructor_rate check (hourly_rate > 0),
    constraint fk_instructor_license_category
        foreign key (license_category_id) references license_category (license_category_id)
        on delete restrict on update cascade
);

create table training_car (
    training_car_id     bigint generated always as identity primary key,
    license_category_id bigint not null,
    plate_number        text not null,
    brand_model         text not null,
    transmission        text not null,

    constraint uq_training_car_plate unique (plate_number),
    constraint ck_training_car_transmission check (transmission in ('manual', 'automatic')),
    constraint fk_training_car_license_category
        foreign key (license_category_id) references license_category (license_category_id)
        on delete restrict on update cascade
);

create table extra_service (
    extra_service_id    bigint generated always as identity primary key,
    title               text not null,
    price               numeric(12, 2) not null,

    constraint uq_extra_service_title unique (title),
    constraint ck_extra_service_price check (price >= 0)
);

create table driving_lesson (
    driving_lesson_id   bigint generated always as identity primary key,
    student_id          bigint not null,
    instructor_id       bigint not null,
    training_car_id     bigint not null,
    lesson_period       tstzrange not null,
    status              text not null,
    score               integer,

    constraint ck_driving_lesson_period check (
        not isempty(lesson_period)
        and lower_inc(lesson_period)
        and not upper_inc(lesson_period)
    ),
    constraint ck_driving_lesson_status check (status in ('scheduled', 'completed', 'cancelled')),
    constraint ck_driving_lesson_score check (score is null or (score between 1 and 5)),
    constraint ck_driving_lesson_score_status check (status = 'completed' or score is null),
    constraint fk_driving_lesson_student
        foreign key (student_id) references student (student_id)
        on delete restrict on update cascade,
    constraint fk_driving_lesson_instructor
        foreign key (instructor_id) references instructor (instructor_id)
        on delete restrict on update cascade,
    constraint fk_driving_lesson_training_car
        foreign key (training_car_id) references training_car (training_car_id)
        on delete restrict on update cascade,
    constraint ex_driving_lesson_instructor_overlap
        exclude using gist (instructor_id with =, lesson_period with &&)
        where (status <> 'cancelled'),
    constraint ex_driving_lesson_car_overlap
        exclude using gist (training_car_id with =, lesson_period with &&)
        where (status <> 'cancelled')
);

create table lesson_service (
    lesson_service_id   bigint generated always as identity primary key,
    driving_lesson_id   bigint not null,
    extra_service_id    bigint not null,

    constraint uq_lesson_service_pair unique (driving_lesson_id, extra_service_id),
    constraint fk_lesson_service_driving_lesson
        foreign key (driving_lesson_id) references driving_lesson (driving_lesson_id)
        on delete cascade on update cascade,
    constraint fk_lesson_service_extra_service
        foreign key (extra_service_id) references extra_service (extra_service_id)
        on delete restrict on update cascade
);

create index ix_student_license_category_id on student (license_category_id);
create index ix_instructor_license_category_id on instructor (license_category_id);
create index ix_training_car_license_category_id on training_car (license_category_id);
create index ix_driving_lesson_student_id on driving_lesson (student_id);
create index ix_driving_lesson_instructor_id on driving_lesson (instructor_id);
create index ix_driving_lesson_training_car_id on driving_lesson (training_car_id);
create index ix_lesson_service_extra_service_id on lesson_service (extra_service_id);
create index ix_instructor_active_rate on instructor (hourly_rate desc, full_name asc) where is_active = true;
