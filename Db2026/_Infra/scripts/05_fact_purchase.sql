do $$
begin
    begin
        create table if not exists public.dim_product (
            product_id bigint primary key,
            product_name text not null
        );

        create table if not exists public.dim_product_group (
            product_group_id bigint primary key,
            group_name text not null
        );

        create table if not exists public.dim_vendor (
            vendor_id bigint primary key,
            vendor_name text not null
        );

        create unique index if not exists ux_resource_time_code
            on public.resource_time (code);
    end;

    begin
        create sequence if not exists public.seq_fact_purchase;

        create table if not exists public.fact_purchase (
            id bigint default nextval('public.seq_fact_purchase') primary key,
            product_id bigint not null references public.dim_product (product_id),
            unit_id bigint not null references public.dim_ranges (id),
            product_group_id bigint not null references public.dim_product_group (product_group_id),
            vendor_id bigint not null references public.dim_vendor (vendor_id),
            quantity numeric(18,4) not null,
            amount numeric(18,2) not null,
            date_add timestamp not null default now(),
            month_code integer not null references public.resource_time (code)
        );

        alter sequence public.seq_fact_purchase owned by public.fact_purchase.id;
    end;

    begin
        comment on table public.dim_product is 'справочник номенклатуры';
        comment on table public.dim_product_group is 'группы номенклатуры';
        comment on table public.dim_vendor is 'справочник поставщиков';

        comment on table public.fact_purchase is 'одна строка на каждый товар в закупке';
        comment on column public.fact_purchase.id is 'код строки закупки';
        comment on column public.fact_purchase.product_id is 'код товара';
        comment on column public.fact_purchase.unit_id is 'код единицы измерения';
        comment on column public.fact_purchase.product_group_id is 'код группы товара при закупке';
        comment on column public.fact_purchase.vendor_id is 'код поставщика';
        comment on column public.fact_purchase.quantity is 'сколько товара закупили в этой единице';
        comment on column public.fact_purchase.amount is 'сумма за товар в этой строке';
        comment on column public.fact_purchase.date_add is 'когда запись добавили в базу';
        comment on column public.fact_purchase.month_code is 'месяц закупки в формате ггггмм';
    end;
end;
$$;
