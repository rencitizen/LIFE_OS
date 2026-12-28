-- Additive household-specific category expansion. Preserve existing IDs and labels for imports and budgets.
begin;
create temporary table expense_category_redesign_seed(parent_name text, child_name text, parent_order integer, child_order integer) on commit drop;
insert into expense_category_redesign_seed values
('食費', '食材費', 1, 101),
('食費', '外食費', 1, 102),
('食費', 'ランチ', 1, 103),
('食費', 'カフェ', 1, 104),
('食費', '飲料', 1, 105),
('住宅', '家賃', 2, 201),
('住宅', '家具', 2, 202),
('住宅', '家電', 2, 203),
('住宅', '引越し', 2, 204),
('水道・光熱費', '電気', 3, 301),
('水道・光熱費', 'ガス', 3, 302),
('水道・光熱費', '水道', 3, 303),
('日用品', '消耗品', 4, 401),
('日用品', '生活雑貨', 4, 402),
('衣服・美容', '私服', 5, 501),
('衣服・美容', '仕事着', 5, 502),
('衣服・美容', '靴', 5, 503),
('衣服・美容', 'バッグ', 5, 504),
('衣服・美容', '美容院', 5, 505),
('衣服・美容', 'スキンケア', 5, 506),
('健康・医療', 'ジム', 6, 601),
('健康・医療', '医療', 6, 602),
('健康・医療', '医薬品', 6, 603),
('趣味・娯楽', 'ゴルフ', 7, 701),
('趣味・娯楽', '料理教室', 7, 702),
('趣味・娯楽', '書籍', 7, 703),
('趣味・娯楽', 'その他娯楽', 7, 704),
('交際費', '飲み会', 8, 801),
('交際費', 'プレゼント', 8, 802),
('交際費', '冠婚葬祭', 8, 803),
('旅行', '宿泊', 9, 901),
('旅行', '旅行交通', 9, 902),
('旅行', '観光', 9, 903),
('旅行', '現地飲食', 9, 904),
('交通費', '電車', 10, 1001),
('交通費', 'タクシー', 10, 1002),
('交通費', 'レンタカー', 10, 1003),
('通信費', '携帯', 11, 1101),
('通信費', 'インターネット', 11, 1102),
('固定サービス', 'サブスク', 12, 1201),
('固定サービス', '会員費', 12, 1202),
('税・社会保障', '税金', 13, 1301),
('税・社会保障', '社会保険', 13, 1302),
('税・社会保障', '民間保険', 13, 1303),
('自動車', '燃料', 14, 1401),
('自動車', '駐車場', 14, 1402),
('自動車', '維持費', 14, 1403),
('教養・教育', '資格', 15, 1501),
('教養・教育', '語学', 15, 1502),
('教養・教育', '教材', 15, 1503);
insert into public.expense_categories(couple_id,name,is_default,sort_order)
select '3dcc0b7f-43ac-48bd-a9b1-d2d98f97bf2a'::uuid,s.parent_name,true,min(s.parent_order)
from expense_category_redesign_seed s
where not exists (select 1 from public.expense_categories c where c.couple_id='3dcc0b7f-43ac-48bd-a9b1-d2d98f97bf2a' and c.name=s.parent_name and c.parent_category_id is null)
group by s.parent_name;
insert into public.expense_categories(couple_id,name,is_default,sort_order,parent_category_id)
select p.couple_id,s.child_name,true,s.child_order,p.id
from expense_category_redesign_seed s join public.expense_categories p on p.name=s.parent_name and p.parent_category_id is null and p.couple_id='3dcc0b7f-43ac-48bd-a9b1-d2d98f97bf2a'
where not exists (select 1 from public.expense_categories c where c.couple_id=p.couple_id and c.parent_category_id=p.id and c.name=s.child_name);
commit;
