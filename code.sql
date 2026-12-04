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


-- 2. Выбрать все склады, находящиеся в Москве, с вакантной должностью заведующего складом.
SELECT *
FROM public."Warhouse"
WHERE warheouse_addres ILIKE '%Москва%'
  AND TRIM(warheouse_manger) = '';


-- 3. Создать таблицу, содержащую данные 1 запроса с указанием адресов складов и их вместимости.
SELECT w.warheouse_number,
       w.warheouse_addres,
       w.capacity
INTO public.september_free_warehouses
FROM public."Warhouse" AS w
WHERE NOT EXISTS (
    SELECT 1
    FROM public.placement AS p
    WHERE p.warhouse_number = w.warheouse_number
      AND EXTRACT(MONTH FROM p.shipment_date) = 9
);


-- 4. В созданную таблицу добавить склады, находящиеся не в Москве.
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


-- 5. Для всех складов с четными номерами, увеличить вместимость в три раза.
UPDATE public.september_free_warehouses
SET capacity = capacity * 3
WHERE MOD(warheouse_number, 2) = 0;


-- 6. Удалить из созданной таблицы все записи для складов без заведующего.
DELETE FROM public.september_free_warehouses AS sfw
WHERE EXISTS (
    SELECT 1
    FROM public."Warhouse" AS w
    WHERE w.warheouse_number = sfw.warheouse_number
      AND (
          w.warheouse_manger IS NULL
          OR TRIM(w.warheouse_manger) = ''
      )
);


-- 7. Посчитать суммарный вес товара, отгруженный на каждый из складов за 2008 год.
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
