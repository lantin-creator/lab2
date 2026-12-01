-- 1. Выбрать номера складов, которые не получали товар в сентябре.
SELECT w.warheouse_number
FROM public."Warhouse" AS w
WHERE NOT EXISTS (
    SELECT 1
    FROM public.placement AS p
    WHERE p.warhouse_number = w.warheouse_number
      AND EXTRACT(MONTH FROM p.shipment_date) = 9
)
ORDER BY w.warheouse_number;


-- 2. Выбрать все склады в Москве с вакантной должностью заведующего.
SELECT *
FROM public."Warhouse"
WHERE warheouse_addres ILIKE '%Москва%'
  AND TRIM(warheouse_manger) = '';


-- 3. Создать таблицу с результатами запроса 1,
CREATE TABLE public.september_free_warehouses AS
SELECT w.warheouse_number,
       w.warheouse_addres,
       w.capacity
FROM public."Warhouse" AS w
WHERE NOT EXISTS (
    SELECT 1
    FROM public.placement AS p
    WHERE p.warhouse_number = w.warheouse_number
      AND EXTRACT(MONTH FROM p.shipment_date) = 9
);

-- 4. Добавить в созданную таблицу склады, находящиеся не в Москве.
INSERT INTO public.september_free_warehouses
    (warheouse_number, warheouse_addres, capacity)
SELECT w.warheouse_number,
       w.warheouse_addres,
       w.capacity
FROM public."Warhouse" AS w
WHERE w.warheouse_addres NOT ILIKE '%Москва%'
  AND NOT EXISTS (
      SELECT 1
      FROM public.september_free_warehouses AS sfw
      WHERE sfw.warheouse_number = w.warheouse_number
);

-- 5. Для складов с чётными номерами увеличить вместимость в три раза.
UPDATE public.september_free_warehouses
SET capacity = capacity * 3
WHERE MOD(warheouse_number, 2) = 0;

-- 6. Удалить из созданной таблицы записи для складов без заведующего.
DELETE FROM public.september_free_warehouses AS sfw
WHERE EXISTS (
    SELECT 1
    FROM public."Warhouse" AS w
    WHERE w.warheouse_number = sfw.warheouse_number
      AND TRIM(w.warheouse_manger) = ''
);

-- 7. Посчитать суммарный вес товаров, отгруженных на каждый склад в 2008 году.
SELECT w.warheouse_number,
       w.warheouse_addres,
       COALESCE(SUM(p.weight), 0) AS total_weight_2008
FROM public."Warhouse" AS w
LEFT JOIN public.placement AS p
       ON p.warhouse_number = w.warheouse_number
      AND p.shipment_date >= DATE '2008-01-01'
      AND p.shipment_date < DATE '2009-01-01'
GROUP BY w.warheouse_number, w.warheouse_addres
ORDER BY w.warheouse_number;