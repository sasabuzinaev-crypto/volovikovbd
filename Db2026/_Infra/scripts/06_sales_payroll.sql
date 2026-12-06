do $$
begin
    begin
        drop table if exists public.fact_sales;
        drop table if exists public.fact_payroll;
    end;

    begin
        create table public.fact_sales (
            month_code integer not null,
            company_id bigint not null,
            revenue numeric(18, 2) not null,
            primary key (month_code, company_id)
        );

        alter table public.fact_sales
            add constraint fk_sales_company foreign key (company_id) references public.dim_company (company_id),
            add constraint fk_sales_month foreign key (month_code) references public.resource_time (code);

        comment on table public.fact_sales is 'выручка за месяц по организации';
        comment on column public.fact_sales.revenue is 'сумма продаж за вычетом возвратов';
    end;

    begin
        create table public.fact_payroll (
            month_code integer not null,
            employee_id bigint not null,
            paid_amount numeric(18, 2) not null,
            primary key (month_code, employee_id)
        );

        alter table public.fact_payroll
            add constraint fk_payroll_employee foreign key (employee_id) references public.dim_employee (employee_id),
            add constraint fk_payroll_month foreign key (month_code) references public.resource_time (code);

        comment on table public.fact_payroll is 'выплаты зарплаты за месяц по сотруднику';
        comment on column public.fact_payroll.month_code is 'месяц фактической выплаты';
        comment on column public.fact_payroll.paid_amount is 'общая выплаченная сотруднику сумма за месяц';
    end;
end;
$$;

select f.company_id, c.company_name, t.year, t.month_start, sum(f.revenue) as revenue
from public.fact_sales f
join public.dim_company c on c.company_id = f.company_id
join public.resource_time t on t.code = f.month_code
group by f.company_id, c.company_name, t.year, t.month_start
order by f.company_id, c.company_name, t.year, t.month_start;

select f.company_id, c.company_name, t.year, t.quarter_number, sum(f.revenue) as revenue
from public.fact_sales f
join public.dim_company c on c.company_id = f.company_id
join public.resource_time t on t.code = f.month_code
group by f.company_id, c.company_name, t.year, t.quarter_number
order by f.company_id, c.company_name, t.year, t.quarter_number;

select f.company_id, c.company_name, t.year, sum(f.revenue) as revenue
from public.fact_sales f
join public.dim_company c on c.company_id = f.company_id
join public.resource_time t on t.code = f.month_code
group by f.company_id, c.company_name, t.year
order by f.company_id, c.company_name, t.year;

select t.year, t.month_start, sum(f.paid_amount) as salary_paid
from public.fact_payroll f
join public.resource_time t on t.code = f.month_code
group by t.year, t.month_start
order by t.year, t.month_start;

select t.year, t.quarter_number, sum(f.paid_amount) as salary_paid
from public.fact_payroll f
join public.resource_time t on t.code = f.month_code
group by t.year, t.quarter_number
order by t.year, t.quarter_number;

select t.year, sum(f.paid_amount) as salary_paid
from public.fact_payroll f
join public.resource_time t on t.code = f.month_code
group by t.year
order by t.year;
