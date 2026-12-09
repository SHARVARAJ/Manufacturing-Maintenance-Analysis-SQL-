use manufacturing_maintenance;

-- 1. total records
select count(*) as total_records
from machine_data;

-- 2. total failures
select count(*) as total_failures
from machine_data
where target = 1;

-- 3. normal records
select count(*) as normal_records
from machine_data
where target = 0;

-- 4. product type distribution
select
    product_type,
    count(*) as total_records
from machine_data
group by product_type;

-- 5. failure type distribution
select
    failure_type,
    count(*) as total_records
from machine_data
group by failure_type
order by total_records desc;


-- step 5: overall failure analysis

-- 6. overall failure rate
select
    count(*) as total_records,

    sum(case
        when target = 1 then 1
        else 0
    end) as total_failures,

    sum(case
        when target = 0 then 1
        else 0
    end) as normal_records,

    round(
        sum(case
            when target = 1 then 1
            else 0
        end) * 100.0 / count(*),
        2
    ) as failure_rate_percent

from machine_data;


-- step 6: failure by product type

select
    product_type,
    count(*) as total_records,

    sum(case
        when target = 1 then 1
        else 0
    end) as total_failures,

    round(
        sum(case
            when target = 1 then 1
            else 0
        end) * 100.0 / count(*),
        2
    ) as failure_rate_percent

from machine_data

group by product_type

order by failure_rate_percent desc;


-- step 7: failure type analysis

select
    failure_type,
    count(*) as failure_count

from machine_data

where target = 1

group by failure_type

order by failure_count desc;


-- step 8: product type + failure type

select
    product_type,
    failure_type,
    count(*) as failure_count

from machine_data

where target = 1

group by product_type, failure_type

order by failure_count desc;


-- step 9: operating condition analysis

select
    target,

    count(*) as total_records,

    round(avg(air_temperature_k), 2)
        as avg_air_temperature_k,

    round(avg(process_temperature_k), 2)
        as avg_process_temperature_k,

    round(avg(rotational_speed_rpm), 2)
        as avg_rpm,

    round(avg(torque_nm), 2)
        as avg_torque_nm,

    round(avg(tool_wear_min), 2)
        as avg_tool_wear_min

from machine_data

group by target;


-- step 10: failed records operating conditions

select
    round(avg(air_temperature_k), 2)
        as avg_air_temperature,

    round(avg(process_temperature_k), 2)
        as avg_process_temperature,

    round(avg(rotational_speed_rpm), 2)
        as avg_rpm,

    round(avg(torque_nm), 2)
        as avg_torque,

    round(avg(tool_wear_min), 2)
        as avg_tool_wear

from machine_data

where target = 1;


-- step 11: normal records operating conditions

select
    round(avg(air_temperature_k), 2)
        as avg_air_temperature,

    round(avg(process_temperature_k), 2)
        as avg_process_temperature,

    round(avg(rotational_speed_rpm), 2)
        as avg_rpm,

    round(avg(torque_nm), 2)
        as avg_torque,

    round(avg(tool_wear_min), 2)
        as avg_tool_wear

from machine_data

where target = 0;


-- step 12: tool wear analysis

select

    case
        when tool_wear_min < 50
            then 'low wear'

        when tool_wear_min between 50 and 100
            then 'medium wear'

        when tool_wear_min between 101 and 150
            then 'high wear'

        else 'critical wear'
    end as wear_category,

    count(*) as total_records,

    sum(case
        when target = 1 then 1
        else 0
    end) as failures,

    round(
        sum(case
            when target = 1 then 1
            else 0
        end) * 100.0 / count(*),
        2
    ) as failure_rate_percent

from machine_data

group by
    case
        when tool_wear_min < 50
            then 'low wear'

        when tool_wear_min between 50 and 100
            then 'medium wear'

        when tool_wear_min between 101 and 150
            then 'high wear'

        else 'critical wear'
    end

order by failure_rate_percent desc;


-- step 13: high tool wear records

select
    udi,
    product_id,
    product_type,
    tool_wear_min,
    torque_nm,
    target,
    failure_type

from machine_data

where tool_wear_min > 100

order by tool_wear_min desc;


-- step 14: high torque records

select
    udi,
    product_id,
    product_type,
    torque_nm,
    tool_wear_min,
    target,
    failure_type

from machine_data

where torque_nm > 60

order by torque_nm desc;


-- step 15: high risk analysis using case

select
    udi,
    product_id,
    product_type,
    tool_wear_min,
    torque_nm,
    target,
    failure_type,

    case
        when target = 1
            then 'high risk'

        when tool_wear_min > 150
             and torque_nm > 60
            then 'high risk'

        when tool_wear_min > 100
            then 'medium risk'

        when torque_nm > 60
            then 'medium risk'

        else 'low risk'
    end as risk_level

from machine_data;


-- step 16: top 20 high risk records

select
    udi,
    product_id,
    product_type,
    tool_wear_min,
    torque_nm,
    rotational_speed_rpm,
    target,
    failure_type,

    case
        when target = 1
            then 'high risk'

        when tool_wear_min > 150
             and torque_nm > 60
            then 'high risk'

        when tool_wear_min > 100
            then 'medium risk'

        when torque_nm > 60
            then 'medium risk'

        else 'low risk'
    end as risk_level

from machine_data

order by
    target desc,
    tool_wear_min desc,
    torque_nm desc

limit 20;


-- step 17: subquery - above average tool wear

select
    udi,
    product_id,
    product_type,
    tool_wear_min,
    target,
    failure_type

from machine_data

where tool_wear_min >
(
    select avg(tool_wear_min)
    from machine_data
)

order by tool_wear_min desc;


-- step 18: subquery - above average torque

select
    udi,
    product_id,
    product_type,
    torque_nm,
    target,
    failure_type

from machine_data

where torque_nm >
(
    select avg(torque_nm)
    from machine_data
)

order by torque_nm desc;


-- step 19: cte - product failure analysis

with productanalysis as
(
    select
        product_type,
        count(*) as total_records,

        sum(case
            when target = 1 then 1
            else 0
        end) as failures

    from machine_data

    group by product_type
)

select
    product_type,
    total_records,
    failures,

    round(
        failures * 100.0 / total_records,
        2
    ) as failure_rate_percent

from productanalysis

order by failure_rate_percent desc;


-- step 20: window function - product ranking

with productfailure as
(
    select
        product_type,
        count(*) as total_records,

        sum(case
            when target = 1 then 1
            else 0
        end) as failures

    from machine_data

    group by product_type
)

select
    product_type,
    total_records,
    failures,

    round(
        failures * 100.0 / total_records,
        2
    ) as failure_rate_percent,

    rank() over
    (
        order by
        failures * 100.0 / total_records desc
    ) as risk_rank

from productfailure;


-- step 21: window function - failure type ranking

with failureanalysis as
(
    select
        failure_type,
        count(*) as failure_count

    from machine_data

    where target = 1

    group by failure_type
)

select
    failure_type,
    failure_count,

    rank() over
    (
        order by failure_count desc
    ) as failure_rank

from failureanalysis;


-- step 22: product reference table

create table if not exists product_types
(
    product_type char(1) primary key,
    product_type_name varchar(50),
    description varchar(255)
);


insert ignore into product_types
(
    product_type,
    product_type_name,
    description
)
values
(
    'l',
    'low quality product',
    'low level product category'
),
(
    'm',
    'medium quality product',
    'medium level product category'
),
(
    'h',
    'high quality product',
    'high level product category'
);


-- step 23: inner join

select
    m.udi,
    m.product_id,
    m.product_type,
    p.product_type_name,
    m.tool_wear_min,
    m.torque_nm,
    m.target,
    m.failure_type

from machine_data m

inner join product_types p

on m.product_type = p.product_type;


-- step 24: join business analysis

select
    p.product_type_name,

    count(m.udi) as total_records,

    sum(
        case
            when m.target = 1 then 1
            else 0
        end
    ) as total_failures,

    round(
        sum(
            case
                when m.target = 1 then 1
                else 0
            end
        ) * 100.0 / count(m.udi),
        2
    ) as failure_rate_percent

from machine_data m

inner join product_types p

on m.product_type = p.product_type

group by p.product_type_name

order by failure_rate_percent desc;


-- step 25: management summary

select

    count(*) as total_records,

    sum(case
        when target = 1 then 1
        else 0
    end) as total_failures,

    sum(case
        when target = 0 then 1
        else 0
    end) as normal_records,

    round(
        sum(case
            when target = 1 then 1
            else 0
        end) * 100.0 / count(*),
        2
    ) as overall_failure_rate,

    round(avg(tool_wear_min), 2)
        as average_tool_wear,

    round(avg(torque_nm), 2)
        as average_torque,

    round(avg(rotational_speed_rpm), 2)
        as average_rpm

from machine_data;