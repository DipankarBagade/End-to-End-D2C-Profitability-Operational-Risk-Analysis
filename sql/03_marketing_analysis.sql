

-- Platform Metrics
SELECT 
    platform,
    SUM(impressions) AS total_impressions,
    SUM(clicks) AS total_clicks,
    SUM(ad_spend) AS total_spend,
    SUM(revenue) AS total_revenue,
    SUM(clicks)::decimal / SUM(impressions) AS ctr,
    SUM(ad_spend) / SUM(clicks) AS cpc,
    SUM(revenue) / SUM(ad_spend) AS roas,
    SUM(ad_spend) / SUM(conversions) AS cpa
FROM ads
GROUP BY platform;

-- Blended Metrics
SELECT 
    SUM(ad_spend) AS total_ad_spend,
    SUM(revenue) AS ads_reported_revenue,
    SUM(revenue) / SUM(ad_spend) AS blended_roas
FROM ads;

-- Scaling Factor
SELECT 
    SUM(ad_spend) * 
    ((SELECT SUM(total_price) 
      FROM orders 
      WHERE order_status='Completed') 
     / SUM(revenue)) AS scaled_ad_spend
FROM ads;