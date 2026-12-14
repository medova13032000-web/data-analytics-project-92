Сценарий атрибуции

WITH paid_sessions AS (
    -- Фильтруем только платные сессии согласно условию
        SELECT 
        visitor_id,
        visit_date,
        source AS utm_source,
        medium AS utm_medium,
        campaign AS utm_campaign
    FROM sessions 
    WHERE medium IN ('cpc', 'cpm', 'cpa', 'youtube', 'cpp', 'tg', 'social')
),
attributed_leads AS (
    -- Присоединяем лиды и ранжируем сессии по времени визита (от поздних к ранним)
    SELECT 
        l.lead_id,
        l.created_at,
        l.amount,
        l.closing_reason,
        l.status_id,
        ps.visitor_id,
        ps.visit_date,
        ps.utm_source,
        ps.utm_medium,
        ps.utm_campaign,
        ROW_NUMBER() OVER (
            PARTITION BY l.lead_id 
            ORDER BY ps.visit_date DESC
        ) AS rn
    FROM leads l
    JOIN paid_sessions ps 
        ON l.visitor_id = ps.visitor_id 
        AND ps.visit_date <= l.created_at
)
-- Выбираем только последнюю платную сессию (rn = 1) для каждого лида (Last Paid Click)
SELECT 
    visitor_id,
    visit_date,
    utm_source,
    utm_medium,
    utm_campaign,
    lead_id,
    created_at,
    amount,
    CASE closing_reason
        WHEN 'successful_sale' THEN 'Успешная продажа'
        WHEN 'not_realized' THEN 'Не реализовано'
        WHEN 'in_progress' THEN 'В работе'
        ELSE NULL
    END AS closing_reason,
    status_id
FROM attributed_leads
WHERE rn = 1
ORDER BY 
    amount DESC NULLS LAST,
    visit_date ASC,
    utm_source ASC,
    utm_medium ASC,
    utm_campaign ASC
LIMIT 10;