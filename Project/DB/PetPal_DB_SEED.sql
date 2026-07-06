-- ──────────────────────────────────────────────
-- Sample data for PetPal DB
-- ──────────────────────────────────────────────
-- Plaintext passwords for reference:
--   john.doe     → Password1!
--   jane.doe     → Password2!
--   admin        → AdminPass1!
-- ──────────────────────────────────────────────
-- NOTE: Generate real hashes before running this script.
-- In Java: System.out.println(new BCryptPasswordEncoder(12).encode("Password1!"));
-- Or online: https://bcrypt-generator.com (cost factor 12)
-- Replace the placeholders below with your generated hashes.
-- ──────────────────────────────────────────────
-- ──────────────────────────────────────────────
-- PetPal DB — Full sample data script
-- Uses subqueries instead of hardcoded IDs
-- to avoid sequence/ordering issues
-- ──────────────────────────────────────────────

BEGIN;

INSERT INTO petpal_db.users (first_name, last_name, email, password_hash, created_at) VALUES
    ('John',  'Doe',    'john.doe@petpal.com',  {HASH_PASSWORD1},  NOW() - INTERVAL '30 days'),
    ('Jane',  'Doe',    'jane.doe@petpal.com',  {HASH_PASSWORD2},  NOW() - INTERVAL '20 days'),
    ('Admin', 'PetPal', 'admin@petpal.com',     {HASH_ADMIN},  NOW() - INTERVAL '60 days');

-- ──────────────────────────────────────────────
-- USER ROLES
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.user_roles (user_id, role_id)
SELECT u.id_user, r.id_role
FROM petpal_db.users u, petpal_db.roles r
WHERE u.email = 'john.doe@petpal.com' AND r.name = 'ROLE_USER'
UNION ALL
SELECT u.id_user, r.id_role
FROM petpal_db.users u, petpal_db.roles r
WHERE u.email = 'jane.doe@petpal.com' AND r.name = 'ROLE_USER'
UNION ALL
SELECT u.id_user, r.id_role
FROM petpal_db.users u, petpal_db.roles r
WHERE u.email = 'admin@petpal.com' AND r.name = 'ROLE_USER'
UNION ALL
SELECT u.id_user, r.id_role
FROM petpal_db.users u, petpal_db.roles r
WHERE u.email = 'admin@petpal.com' AND r.name = 'ROLE_ADMIN';

-- ──────────────────────────────────────────────
-- ANIMAL KINGDOMS
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.animal_kingdoms (kingdom_name) VALUES
    ('Mammalia'),
    ('Aves'),
    ('Reptilia');

-- ──────────────────────────────────────────────
-- ANIMAL TYPES
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.animal_types (type_name, kingdom)
SELECT 'Dog',      id_kingdom FROM petpal_db.animal_kingdoms WHERE kingdom_name = 'Mammalia'
UNION ALL
SELECT 'Cat',      id_kingdom FROM petpal_db.animal_kingdoms WHERE kingdom_name = 'Mammalia'
UNION ALL
SELECT 'Rabbit',   id_kingdom FROM petpal_db.animal_kingdoms WHERE kingdom_name = 'Mammalia'
UNION ALL
SELECT 'Parrot',   id_kingdom FROM petpal_db.animal_kingdoms WHERE kingdom_name = 'Aves'
UNION ALL
SELECT 'Canary',   id_kingdom FROM petpal_db.animal_kingdoms WHERE kingdom_name = 'Aves'
UNION ALL
SELECT 'Tortoise', id_kingdom FROM petpal_db.animal_kingdoms WHERE kingdom_name = 'Reptilia';

-- ──────────────────────────────────────────────
-- BREEDS
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.breeds (breed_name, animal_type)
SELECT 'Labrador Retriever', id_type FROM petpal_db.animal_types WHERE type_name = 'Dog'
UNION ALL
SELECT 'German Shepherd',    id_type FROM petpal_db.animal_types WHERE type_name = 'Dog'
UNION ALL
SELECT 'Golden Retriever',   id_type FROM petpal_db.animal_types WHERE type_name = 'Dog'
UNION ALL
SELECT 'Bulldog',            id_type FROM petpal_db.animal_types WHERE type_name = 'Dog'
UNION ALL
SELECT 'Persian',            id_type FROM petpal_db.animal_types WHERE type_name = 'Cat'
UNION ALL
SELECT 'Maine Coon',         id_type FROM petpal_db.animal_types WHERE type_name = 'Cat'
UNION ALL
SELECT 'Siamese',            id_type FROM petpal_db.animal_types WHERE type_name = 'Cat'
UNION ALL
SELECT 'Holland Lop',        id_type FROM petpal_db.animal_types WHERE type_name = 'Rabbit'
UNION ALL
SELECT 'African Grey',       id_type FROM petpal_db.animal_types WHERE type_name = 'Parrot'
UNION ALL
SELECT 'Domestic Canary',    id_type FROM petpal_db.animal_types WHERE type_name = 'Canary'
UNION ALL
SELECT 'Hermann Tortoise',   id_type FROM petpal_db.animal_types WHERE type_name = 'Tortoise';

-- ──────────────────────────────────────────────
-- PETS
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.pets (name, owner, breed, birth_date)
SELECT 'Buddy', u.id_user, b.id_breed, DATE '2021-03-15'
FROM petpal_db.users u, petpal_db.breeds b
WHERE u.email = 'john.doe@petpal.com' AND b.breed_name = 'Labrador Retriever'
UNION ALL
SELECT 'Max', u.id_user, b.id_breed, DATE '2020-07-22'
FROM petpal_db.users u, petpal_db.breeds b
WHERE u.email = 'john.doe@petpal.com' AND b.breed_name = 'German Shepherd'
UNION ALL
SELECT 'Whiskers', u.id_user, b.id_breed, DATE '2022-01-10'
FROM petpal_db.users u, petpal_db.breeds b
WHERE u.email = 'jane.doe@petpal.com' AND b.breed_name = 'Persian'
UNION ALL
SELECT 'Luna', u.id_user, b.id_breed, DATE '2023-05-05'
FROM petpal_db.users u, petpal_db.breeds b
WHERE u.email = 'jane.doe@petpal.com' AND b.breed_name = 'Siamese';

-- ──────────────────────────────────────────────
-- VET CLINICS
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.vet_clinics (clinic_name, address, city, phone_number, email, latitude, longitude, cover_image) VALUES
    ('PetPal Veterinary Center', 'Calle Mayor 12',     'Murcia',   '+34600111222', 'murcia@petpalvet.com',   37.9922, -1.1307, NULL),
    ('Clínica Veterinaria Sol',  'Avenida del Sol 45', 'Alicante', '+34600333444', 'alicante@petpalvet.com', 38.3452, -0.4810, NULL),
    ('Animal Care Clinic',       'Calle Gran Vía 8',   'Madrid',   '+34600555666', 'madrid@petpalvet.com',   40.4168, -3.7038, NULL);

-- ──────────────────────────────────────────────
-- DOCTORS
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.doctors (first_name, last_name, clinic)
SELECT 'Carlos', 'García',    id_clinic FROM petpal_db.vet_clinics WHERE clinic_name = 'PetPal Veterinary Center'
UNION ALL
SELECT 'Laura',  'Martínez',  id_clinic FROM petpal_db.vet_clinics WHERE clinic_name = 'PetPal Veterinary Center'
UNION ALL
SELECT 'Pedro',  'Sánchez',   id_clinic FROM petpal_db.vet_clinics WHERE clinic_name = 'Clínica Veterinaria Sol'
UNION ALL
SELECT 'Ana',    'López',     id_clinic FROM petpal_db.vet_clinics WHERE clinic_name = 'Clínica Veterinaria Sol'
UNION ALL
SELECT 'Miguel', 'Fernández', id_clinic FROM petpal_db.vet_clinics WHERE clinic_name = 'Animal Care Clinic';

-- ──────────────────────────────────────────────
-- DOCTOR VISITS
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.doctor_visits (doctor, pet, "user", visit_datetime, status, observation)
SELECT
    (SELECT id_doctor FROM petpal_db.doctors WHERE first_name = 'Carlos' AND last_name = 'García'),
    (SELECT id_pet    FROM petpal_db.pets    WHERE name = 'Buddy'),
    (SELECT id_user   FROM petpal_db.users   WHERE email = 'john.doe@petpal.com'),
    NOW() - INTERVAL '60 days', 'COMPLETED', 'Annual checkup. Buddy is in great health.'
UNION ALL
SELECT
    (SELECT id_doctor FROM petpal_db.doctors WHERE first_name = 'Laura'  AND last_name = 'Martínez'),
    (SELECT id_pet    FROM petpal_db.pets    WHERE name = 'Max'),
    (SELECT id_user   FROM petpal_db.users   WHERE email = 'john.doe@petpal.com'),
    NOW() - INTERVAL '30 days', 'COMPLETED', 'Vaccination updated for Max.'
UNION ALL
SELECT
    (SELECT id_doctor FROM petpal_db.doctors WHERE first_name = 'Pedro'  AND last_name = 'Sánchez'),
    (SELECT id_pet    FROM petpal_db.pets    WHERE name = 'Whiskers'),
    (SELECT id_user   FROM petpal_db.users   WHERE email = 'jane.doe@petpal.com'),
    NOW() - INTERVAL '10 days', 'COMPLETED', 'Whiskers had a minor skin irritation, prescribed cream.'
UNION ALL
SELECT
    (SELECT id_doctor FROM petpal_db.doctors WHERE first_name = 'Carlos' AND last_name = 'García'),
    (SELECT id_pet    FROM petpal_db.pets    WHERE name = 'Buddy'),
    (SELECT id_user   FROM petpal_db.users   WHERE email = 'john.doe@petpal.com'),
    NOW() + INTERVAL '7 days', 'PENDING', NULL
UNION ALL
SELECT
    (SELECT id_doctor FROM petpal_db.doctors WHERE first_name = 'Ana'    AND last_name = 'López'),
    (SELECT id_pet    FROM petpal_db.pets    WHERE name = 'Luna'),
    (SELECT id_user   FROM petpal_db.users   WHERE email = 'jane.doe@petpal.com'),
    NOW() + INTERVAL '14 days', 'PENDING', NULL
UNION ALL
SELECT
    (SELECT id_doctor FROM petpal_db.doctors WHERE first_name = 'Laura'  AND last_name = 'Martínez'),
    (SELECT id_pet    FROM petpal_db.pets    WHERE name = 'Max'),
    (SELECT id_user   FROM petpal_db.users   WHERE email = 'john.doe@petpal.com'),
    NOW() + INTERVAL '3 days', 'SCHEDULED', NULL;

-- ──────────────────────────────────────────────
-- CARETAKERS
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.caretakers (first_name, last_name, phone_number, email, address, type_id, description, caretaker_title)
SELECT 'Maria',  'Lopez',   '+34611222333', 'maria@petpal.com',   'Calle Luna 5, Murcia',     id_type, 'Experienced dog sitter with 5 years of practice.',         'Professional Dog Sitter'
FROM petpal_db.caretaker_type WHERE type = 'PERSON'
UNION ALL
SELECT 'Carlos', 'Ruiz',    '+34622333444', 'carlos@petpal.com',  'Avenida Mar 12, Alicante', id_type, 'Certified cat and small animal caretaker.',                 'Cat & Small Animal Specialist'
FROM petpal_db.caretaker_type WHERE type = 'PERSON'
UNION ALL
SELECT 'Sofia',  'Mendez',  '+34633444555', 'sofia@petpal.com',   'Calle Sol 3, Valencia',    id_type, 'Passionate about animals, available 7 days a week.',        'Full-Time Pet Sitter'
FROM petpal_db.caretaker_type WHERE type = 'PERSON'
UNION ALL
SELECT 'Piti',   'Hotel',   '+34644555666', 'piti@petpal.com',    'Gran Vía 100, Madrid',     id_type, 'Luxury pet hotel with 24/7 supervision and play areas.',    'Luxury Pet Hotel'
FROM petpal_db.caretaker_type WHERE type = 'ACCOMMODATION'
UNION ALL
SELECT 'Amigos', 'Animals', '+34655666777', 'amigos@petpal.com',  'Calle Verde 22, Murcia',   id_type, 'Cozy pet accommodation with garden and indoor facilities.', 'Pet Boarding House'
FROM petpal_db.caretaker_type WHERE type = 'ACCOMMODATION';

-- ──────────────────────────────────────────────
-- CARETAKER VISITS
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.caretaker_visits (caretaker_id, user_id, start_date, end_date, status, pet_id)
SELECT
    (SELECT id_caretaker FROM petpal_db.caretakers WHERE email = 'maria@petpal.com'),
    (SELECT id_user      FROM petpal_db.users      WHERE email = 'john.doe@petpal.com'),
    CURRENT_DATE - 45, CURRENT_DATE - 40, 'COMPLETED',
    (SELECT id_pet       FROM petpal_db.pets        WHERE name = 'Buddy')
UNION ALL
SELECT
    (SELECT id_caretaker FROM petpal_db.caretakers WHERE email = 'piti@petpal.com'),
    (SELECT id_user      FROM petpal_db.users      WHERE email = 'john.doe@petpal.com'),
    CURRENT_DATE - 20, CURRENT_DATE - 15, 'COMPLETED',
    (SELECT id_pet       FROM petpal_db.pets        WHERE name = 'Max')
UNION ALL
SELECT
    (SELECT id_caretaker FROM petpal_db.caretakers WHERE email = 'carlos@petpal.com'),
    (SELECT id_user      FROM petpal_db.users      WHERE email = 'jane.doe@petpal.com'),
    CURRENT_DATE - 10, CURRENT_DATE - 8,  'COMPLETED',
    (SELECT id_pet       FROM petpal_db.pets        WHERE name = 'Whiskers')
UNION ALL
SELECT
    (SELECT id_caretaker FROM petpal_db.caretakers WHERE email = 'maria@petpal.com'),
    (SELECT id_user      FROM petpal_db.users      WHERE email = 'john.doe@petpal.com'),
    CURRENT_DATE + 7,  CURRENT_DATE + 10, 'PENDING',
    (SELECT id_pet       FROM petpal_db.pets        WHERE name = 'Buddy')
UNION ALL
SELECT
    (SELECT id_caretaker FROM petpal_db.caretakers WHERE email = 'amigos@petpal.com'),
    (SELECT id_user      FROM petpal_db.users      WHERE email = 'jane.doe@petpal.com'),
    CURRENT_DATE + 14, CURRENT_DATE + 21, 'PENDING',
    (SELECT id_pet       FROM petpal_db.pets        WHERE name = 'Luna')
UNION ALL
SELECT
    (SELECT id_caretaker FROM petpal_db.caretakers WHERE email = 'sofia@petpal.com'),
    (SELECT id_user      FROM petpal_db.users      WHERE email = 'john.doe@petpal.com'),
    CURRENT_DATE + 3,  CURRENT_DATE + 5,  'SCHEDULED',
    (SELECT id_pet       FROM petpal_db.pets        WHERE name = 'Max');

-- ──────────────────────────────────────────────
-- FAVORITE CLINICS
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.favorite_clinics ("user", clinic)
SELECT u.id_user, c.id_clinic
FROM petpal_db.users u, petpal_db.vet_clinics c
WHERE u.email = 'john.doe@petpal.com' AND c.clinic_name = 'PetPal Veterinary Center'
UNION ALL
SELECT u.id_user, c.id_clinic
FROM petpal_db.users u, petpal_db.vet_clinics c
WHERE u.email = 'john.doe@petpal.com' AND c.clinic_name = 'Clínica Veterinaria Sol'
UNION ALL
SELECT u.id_user, c.id_clinic
FROM petpal_db.users u, petpal_db.vet_clinics c
WHERE u.email = 'jane.doe@petpal.com' AND c.clinic_name = 'Animal Care Clinic';

-- ──────────────────────────────────────────────
-- FAVORITE CARETAKERS
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.favorite_caretakers ("user", caretaker)
SELECT u.id_user, c.id_caretaker
FROM petpal_db.users u, petpal_db.caretakers c
WHERE u.email = 'john.doe@petpal.com' AND c.email = 'maria@petpal.com'
UNION ALL
SELECT u.id_user, c.id_caretaker
FROM petpal_db.users u, petpal_db.caretakers c
WHERE u.email = 'john.doe@petpal.com' AND c.email = 'piti@petpal.com'
UNION ALL
SELECT u.id_user, c.id_caretaker
FROM petpal_db.users u, petpal_db.caretakers c
WHERE u.email = 'jane.doe@petpal.com' AND c.email = 'carlos@petpal.com';

-- ──────────────────────────────────────────────
-- ARTICLES
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.articles (title, subtitle, content, animal_type, cover_image, created_at)
SELECT
    'How to Care for Your Labrador',
    'Tips for a happy and healthy Lab',
    'Labradors are energetic dogs that require daily exercise and a balanced diet...',
    id_type, NULL, NOW() - INTERVAL '30 days'
FROM petpal_db.animal_types WHERE type_name = 'Dog'
UNION ALL
SELECT
    'Understanding Cat Behaviour',
    'What your cat is really trying to tell you',
    'Cats communicate through body language, vocalizations, and behaviour patterns...',
    id_type, NULL, NOW() - INTERVAL '20 days'
FROM petpal_db.animal_types WHERE type_name = 'Cat'
UNION ALL
SELECT
    'Rabbit Diet 101',
    'Everything you need to know about feeding',
    'A healthy rabbit diet consists mainly of hay, fresh vegetables, and water...',
    id_type, NULL, NOW() - INTERVAL '10 days'
FROM petpal_db.animal_types WHERE type_name = 'Rabbit'
UNION ALL
SELECT
    'Vaccination Schedule for Dogs',
    'Keep your dog protected year-round',
    'Core vaccines for dogs include distemper, parvovirus, and rabies...',
    id_type, NULL, NOW() - INTERVAL '5 days'
FROM petpal_db.animal_types WHERE type_name = 'Dog'
UNION ALL
SELECT
    'Indoor vs Outdoor Cats',
    'Pros and cons for your feline friend',
    'While outdoor cats enjoy more stimulation, indoor cats tend to live longer...',
    id_type, NULL, NOW() - INTERVAL '2 days'
FROM petpal_db.animal_types WHERE type_name = 'Cat';

-- ──────────────────────────────────────────────
-- PRODUCT CATEGORIES
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.product_categories (name) VALUES
    ('Food & Treats'),
    ('Toys'),
    ('Health & Grooming'),
    ('Accessories'),
    ('Beds & Furniture');

-- ──────────────────────────────────────────────
-- PRODUCTS
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.products (product_name, description, unit_price, stock, category_id)
SELECT 'Premium Dog Food 5kg',           'High-protein dry food for adult dogs.',         24.99, 100, id_category FROM petpal_db.product_categories WHERE name = 'Food & Treats'
UNION ALL
SELECT 'Cat Treat Variety Pack',         'Assorted treats for cats, 12 flavours.',         8.99, 200, id_category FROM petpal_db.product_categories WHERE name = 'Food & Treats'
UNION ALL
SELECT 'Rope Chew Toy',                  'Durable rope toy for medium to large dogs.',      6.49,  80, id_category FROM petpal_db.product_categories WHERE name = 'Toys'
UNION ALL
SELECT 'Feather Wand for Cats',          'Interactive feather wand to keep cats active.',   4.99, 150, id_category FROM petpal_db.product_categories WHERE name = 'Toys'
UNION ALL
SELECT 'Flea & Tick Collar',             'Waterproof collar, protection for 8 months.',    14.99,  60, id_category FROM petpal_db.product_categories WHERE name = 'Health & Grooming'
UNION ALL
SELECT 'Pet Shampoo 500ml',              'Hypoallergenic shampoo for sensitive skin.',      9.99,  90, id_category FROM petpal_db.product_categories WHERE name = 'Health & Grooming'
UNION ALL
SELECT 'Adjustable Dog Harness',         'Comfortable and escape-proof, sizes S-XL.',      19.99,  70, id_category FROM petpal_db.product_categories WHERE name = 'Accessories'
UNION ALL
SELECT 'Cat Carrier Bag',                'Breathable carrier suitable for cats up to 6kg.',29.99,  40, id_category FROM petpal_db.product_categories WHERE name = 'Accessories'
UNION ALL
SELECT 'Orthopedic Dog Bed L',           'Memory foam bed, washable cover, size L.',       49.99,  30, id_category FROM petpal_db.product_categories WHERE name = 'Beds & Furniture'
UNION ALL
SELECT 'Cat Tree with Scratching Post',  'Multi-level cat tree, 120cm tall.',              69.99,  20, id_category FROM petpal_db.product_categories WHERE name = 'Beds & Furniture';

-- ──────────────────────────────────────────────
-- PAYMENT METHODS
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.payment_methods (user_id, type, details)
SELECT id_user, 'CREDIT_CARD', '{"last4":"1234","brand":"Visa","expiry":"12/27"}'
FROM petpal_db.users WHERE email = 'john.doe@petpal.com'
UNION ALL
SELECT id_user, 'PAYPAL', '{"email":"john.doe@petpal.com"}'
FROM petpal_db.users WHERE email = 'john.doe@petpal.com'
UNION ALL
SELECT id_user, 'CREDIT_CARD', '{"last4":"5678","brand":"Mastercard","expiry":"08/26"}'
FROM petpal_db.users WHERE email = 'jane.doe@petpal.com';

-- ──────────────────────────────────────────────
-- DELIVERIES
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.deliveries (address, country, postal_code, id_status, shipped_at, delivered_at)
SELECT 'Calle Mayor 12',     'Spain', '30001', id_status, NOW() - INTERVAL '25 days', NOW() - INTERVAL '22 days'
FROM petpal_db.delivery_status WHERE status = 'DELIVERED'
UNION ALL
SELECT 'Avenida del Sol 45', 'Spain', '03001', id_status, NOW() - INTERVAL '3 days',  NULL
FROM petpal_db.delivery_status WHERE status = 'SHIPPED'
UNION ALL
SELECT 'Calle Mayor 12',     'Spain', '30001', id_status, NULL, NULL
FROM petpal_db.delivery_status WHERE status = 'PENDING';

-- ──────────────────────────────────────────────
-- ORDERS
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.orders (id_user, id_delivery, payment_method_id, total_price, created_at)
SELECT
    (SELECT id_user     FROM petpal_db.users            WHERE email = 'john.doe@petpal.com'),
    (SELECT id_delivery FROM petpal_db.deliveries       WHERE address = 'Calle Mayor 12'     AND id_status = (SELECT id_status FROM petpal_db.delivery_status WHERE status = 'DELIVERED')),
    (SELECT id_payment  FROM petpal_db.payment_methods  WHERE user_id = (SELECT id_user FROM petpal_db.users WHERE email = 'john.doe@petpal.com') AND type = 'CREDIT_CARD'),
    31.48, NOW() - INTERVAL '26 days'
UNION ALL
SELECT
    (SELECT id_user     FROM petpal_db.users            WHERE email = 'john.doe@petpal.com'),
    (SELECT id_delivery FROM petpal_db.deliveries       WHERE address = 'Avenida del Sol 45' AND id_status = (SELECT id_status FROM petpal_db.delivery_status WHERE status = 'SHIPPED')),
    (SELECT id_payment  FROM petpal_db.payment_methods  WHERE user_id = (SELECT id_user FROM petpal_db.users WHERE email = 'john.doe@petpal.com') AND type = 'PAYPAL'),
    14.99, NOW() - INTERVAL '4 days'
UNION ALL
SELECT
    (SELECT id_user     FROM petpal_db.users            WHERE email = 'jane.doe@petpal.com'),
    (SELECT id_delivery FROM petpal_db.deliveries       WHERE address = 'Calle Mayor 12'     AND id_status = (SELECT id_status FROM petpal_db.delivery_status WHERE status = 'PENDING')),
    (SELECT id_payment  FROM petpal_db.payment_methods  WHERE user_id = (SELECT id_user FROM petpal_db.users WHERE email = 'jane.doe@petpal.com') AND type = 'CREDIT_CARD'),
    79.98, NOW() - INTERVAL '1 day';

-- ──────────────────────────────────────────────
-- ORDER PRODUCTS
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.orders_products (order_id, product_id, quantity, unit_price)
SELECT
    (SELECT id_order   FROM petpal_db.orders   WHERE total_price = 31.48),
    (SELECT id_product FROM petpal_db.products WHERE product_name = 'Premium Dog Food 5kg'),
    1, 24.99
UNION ALL
SELECT
    (SELECT id_order   FROM petpal_db.orders   WHERE total_price = 31.48),
    (SELECT id_product FROM petpal_db.products WHERE product_name = 'Rope Chew Toy'),
    1, 6.49
UNION ALL
SELECT
    (SELECT id_order   FROM petpal_db.orders   WHERE total_price = 14.99),
    (SELECT id_product FROM petpal_db.products WHERE product_name = 'Flea & Tick Collar'),
    1, 14.99
UNION ALL
SELECT
    (SELECT id_order   FROM petpal_db.orders   WHERE total_price = 79.98),
    (SELECT id_product FROM petpal_db.products WHERE product_name = 'Orthopedic Dog Bed L'),
    1, 49.99
UNION ALL
SELECT
    (SELECT id_order   FROM petpal_db.orders   WHERE total_price = 79.98),
    (SELECT id_product FROM petpal_db.products WHERE product_name = 'Feather Wand for Cats'),
    2, 4.99;

-- ──────────────────────────────────────────────
-- REVIEWS
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.reviews (review_title, review_text, rating, id_user, id_product, created_at)
SELECT
    'Great food!', 'Buddy loves this kibble, coat looks amazing.', 5,
    (SELECT id_user    FROM petpal_db.users    WHERE email = 'john.doe@petpal.com'),
    (SELECT id_product FROM petpal_db.products WHERE product_name = 'Premium Dog Food 5kg'),
    NOW() - INTERVAL '20 days'
UNION ALL
SELECT
    'Good toy', 'Rope toy held up well, Max plays with it every day.', 4,
    (SELECT id_user    FROM petpal_db.users    WHERE email = 'john.doe@petpal.com'),
    (SELECT id_product FROM petpal_db.products WHERE product_name = 'Rope Chew Toy'),
    NOW() - INTERVAL '18 days'
UNION ALL
SELECT
    'Works as described', 'Flea collar kept ticks away all summer.', 5,
    (SELECT id_user    FROM petpal_db.users    WHERE email = 'john.doe@petpal.com'),
    (SELECT id_product FROM petpal_db.products WHERE product_name = 'Flea & Tick Collar'),
    NOW() - INTERVAL '2 days'
UNION ALL
SELECT
    'Perfect bed', 'Luna sleeps on this all day, worth every penny.', 5,
    (SELECT id_user    FROM petpal_db.users    WHERE email = 'jane.doe@petpal.com'),
    (SELECT id_product FROM petpal_db.products WHERE product_name = 'Orthopedic Dog Bed L'),
    NOW() - INTERVAL '1 day';

-- ──────────────────────────────────────────────
-- CART
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.cart (user_id)
SELECT id_user FROM petpal_db.users WHERE email = 'john.doe@petpal.com'
UNION ALL
SELECT id_user FROM petpal_db.users WHERE email = 'jane.doe@petpal.com';

-- CART ITEMS

INSERT INTO petpal_db.cart_items (cart_id, product_id, quantity)
SELECT
    (SELECT id_cart    FROM petpal_db.cart     WHERE user_id = (SELECT id_user FROM petpal_db.users WHERE email = 'john.doe@petpal.com')),
    (SELECT id_product FROM petpal_db.products WHERE product_name = 'Cat Treat Variety Pack'),
    2
UNION ALL
SELECT
    (SELECT id_cart    FROM petpal_db.cart     WHERE user_id = (SELECT id_user FROM petpal_db.users WHERE email = 'john.doe@petpal.com')),
    (SELECT id_product FROM petpal_db.products WHERE product_name = 'Pet Shampoo 500ml'),
    1
UNION ALL
SELECT
    (SELECT id_cart    FROM petpal_db.cart     WHERE user_id = (SELECT id_user FROM petpal_db.users WHERE email = 'jane.doe@petpal.com')),
    (SELECT id_product FROM petpal_db.products WHERE product_name = 'Cat Tree with Scratching Post'),
    1;

-- ──────────────────────────────────────────────
-- WISHLIST
-- ──────────────────────────────────────────────

INSERT INTO petpal_db.wishlist (user_id)
SELECT id_user FROM petpal_db.users WHERE email = 'john.doe@petpal.com'
UNION ALL
SELECT id_user FROM petpal_db.users WHERE email = 'jane.doe@petpal.com';

-- WISHLIST ITEMS

INSERT INTO petpal_db.wishlist_items (wishlist_id, product_id)
SELECT
    (SELECT id_wishlist FROM petpal_db.wishlist  WHERE user_id = (SELECT id_user FROM petpal_db.users WHERE email = 'john.doe@petpal.com')),
    (SELECT id_product  FROM petpal_db.products  WHERE product_name = 'Adjustable Dog Harness')
UNION ALL
SELECT
    (SELECT id_wishlist FROM petpal_db.wishlist  WHERE user_id = (SELECT id_user FROM petpal_db.users WHERE email = 'john.doe@petpal.com')),
    (SELECT id_product  FROM petpal_db.products  WHERE product_name = 'Orthopedic Dog Bed L')
UNION ALL
SELECT
    (SELECT id_wishlist FROM petpal_db.wishlist  WHERE user_id = (SELECT id_user FROM petpal_db.users WHERE email = 'jane.doe@petpal.com')),
    (SELECT id_product  FROM petpal_db.products  WHERE product_name = 'Cat Carrier Bag')
UNION ALL
SELECT
    (SELECT id_wishlist FROM petpal_db.wishlist  WHERE user_id = (SELECT id_user FROM petpal_db.users WHERE email = 'jane.doe@petpal.com')),
    (SELECT id_product  FROM petpal_db.products  WHERE product_name = 'Cat Tree with Scratching Post');

END;
