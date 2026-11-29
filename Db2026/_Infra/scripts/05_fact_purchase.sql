do $$
begin
    begin
        create sequence if not exists public.seq_fact_purchase;

        create table if not exists public.fact_purchase (
            id bigint default nextval('public.seq_fact_purchase') primary key,
            product_id bigint not null references public.dim_product (product_id),
            unit_id bigint not null references public.dim_ranges (id),
            product_group_id bigint not null references public.dim_product_group (product_group_id),
            vendor_id bigint not null references public.dim_vendor (vendor_id),
            quantity numeric(18, 4) not null,
            amount numeric(18, 2) not null,
            date_add timestamp not null default now(),
            month_code integer not null references public.resource_time (code)
        );

        alter sequence public.seq_fact_purchase owned by public.fact_purchase.id;
    end;

    begin
        comment on table public.fact_purchase is 'строки закупки продукции';
        comment on column public.fact_purchase.id is 'код строки закупки';
        comment on column public.fact_purchase.product_id is 'код номенклатуры';
        comment on column public.fact_purchase.unit_id is 'код единицы измерения';
        comment on column public.fact_purchase.product_group_id is 'код группы номенклатуры';
        comment on column public.fact_purchase.vendor_id is 'код поставщика';
        comment on column public.fact_purchase.quantity is 'количество закупленного товара';
        comment on column public.fact_purchase.amount is 'сумма по строке закупки';
        comment on column public.fact_purchase.date_add is 'дата вставки строки';
        comment on column public.fact_purchase.month_code is 'месяц закупки в формате ггггмм';
    end;
end;
$$;
