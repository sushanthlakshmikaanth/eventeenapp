-- Create user_preferences table
CREATE TABLE IF NOT EXISTS user_preferences (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE UNIQUE,
    has_seen_onboarding BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create an index on user_id for faster queries
CREATE INDEX IF NOT EXISTS idx_user_preferences_user_id ON user_preferences(user_id);

-- Enable Row Level Security
ALTER TABLE user_preferences ENABLE ROW LEVEL SECURITY;

-- Create policy to allow users to read their own preferences
CREATE POLICY "Users can read own preferences" ON user_preferences
    FOR SELECT USING (auth.uid() = user_id);

-- Create policy to allow users to insert their own preferences
CREATE POLICY "Users can insert own preferences" ON user_preferences
    FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Create policy to allow users to update their own preferences
CREATE POLICY "Users can update own preferences" ON user_preferences
    FOR UPDATE USING (auth.uid() = user_id);

-- Create a function to automatically update the updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create a trigger to automatically update the updated_at column
CREATE TRIGGER update_user_preferences_updated_at
    BEFORE UPDATE ON user_preferences
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Create vendor table for real-time vendor data
CREATE TABLE IF NOT EXISTS vendors (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name TEXT NOT NULL,
    category TEXT NOT NULL CHECK (category IN (
        'Videographers', 
        'Photographers', 
        'DJ', 
        'Wedding', 
        'Mehandi', 
        'Musicians', 
        'Catering', 
        'Decorators', 
        'Florists', 
        'Venues',
        'Transportation',
        'Security',
        'Entertainment'
    )),
    subcategory TEXT,
    description TEXT,
    location TEXT NOT NULL,
    city TEXT NOT NULL,
    state TEXT NOT NULL,
    price_range_min INTEGER,
    price_range_max INTEGER,
    currency TEXT DEFAULT '₹',
    rating DECIMAL(2,1) DEFAULT 0.0 CHECK (rating >= 0.0 AND rating <= 5.0),
    review_count INTEGER DEFAULT 0,
    phone TEXT,
    email TEXT,
    website TEXT,
    social_media JSONB, -- For storing social media links
    portfolio_images TEXT[], -- Array of image URLs
    services TEXT[], -- Array of services offered
    availability JSONB, -- For storing availability calendar
    is_verified BOOLEAN DEFAULT false,
    is_featured BOOLEAN DEFAULT false,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_vendors_category ON vendors(category);
CREATE INDEX IF NOT EXISTS idx_vendors_city ON vendors(city);
CREATE INDEX IF NOT EXISTS idx_vendors_rating ON vendors(rating);
CREATE INDEX IF NOT EXISTS idx_vendors_is_featured ON vendors(is_featured);
CREATE INDEX IF NOT EXISTS idx_vendors_is_active ON vendors(is_active);
CREATE INDEX IF NOT EXISTS idx_vendors_price_range ON vendors(price_range_min, price_range_max);

-- Enable Row Level Security for vendors
ALTER TABLE vendors ENABLE ROW LEVEL SECURITY;

-- Create policy to allow all users to read active vendors
CREATE POLICY "Users can read active vendors" ON vendors
    FOR SELECT USING (is_active = true);

-- Create policy to allow authenticated users to read all vendors
CREATE POLICY "Authenticated users can read all vendors" ON vendors
    FOR SELECT USING (auth.role() = 'authenticated');

-- Apply the updated_at trigger to vendors table
CREATE TRIGGER update_vendors_updated_at
    BEFORE UPDATE ON vendors
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Insert sample vendor data
INSERT INTO vendors (name, category, subcategory, description, location, city, state, price_range_min, price_range_max, rating, review_count, phone, email, services, is_featured, is_verified) VALUES
-- Videographers
('Prime Vision Studios', 'Videographers', 'Wedding Videography', 'Professional wedding videography with cinematic approach', 'Anna Nagar, Chennai', 'Chennai', 'Tamil Nadu', 15000, 25000, 4.8, 234, '+91-9876543210', 'contact@primevision.com', ARRAY['Wedding Films', 'Pre-wedding Shoots', 'Drone Videography'], true, true),
('Creative Lens Productions', 'Videographers', 'Event Videography', 'Creative event videography and live streaming services', 'Bandra, Mumbai', 'Mumbai', 'Maharashtra', 20000, 35000, 4.9, 189, '+91-9876543211', 'info@creativelens.com', ARRAY['Event Coverage', 'Live Streaming', 'Documentary'], true, true),
('Moment Makers', 'Videographers', 'Corporate Videos', 'Corporate and commercial video production', 'Koramangala, Bangalore', 'Bangalore', 'Karnataka', 18000, 30000, 4.7, 156, '+91-9876543212', 'hello@momentmakers.com', ARRAY['Corporate Films', 'Product Videos', 'Training Videos'], false, true),

-- Photographers (Make sure category is exactly "Photographers")
('Pixel Perfect Photography', 'Photographers', 'Wedding Photography', 'Artistic wedding photography with natural storytelling', 'Jubilee Hills, Hyderabad', 'Hyderabad', 'Telangana', 12000, 22000, 4.8, 298, '+91-9876543213', 'info@pixelperfect.com', ARRAY['Wedding Photography', 'Candid Shots', 'Traditional Photography'], true, true),
('Frame & Focus Studios', 'Photographers', 'Portrait Photography', 'Professional portrait and event photography', 'CP, New Delhi', 'New Delhi', 'Delhi', 15000, 28000, 4.6, 167, '+91-9876543214', 'contact@framefocus.com', ARRAY['Portraits', 'Fashion Photography', 'Event Photography'], true, true),
('Lens Craft', 'Photographers', 'Pre-wedding Photography', 'Creative pre-wedding and couple photography', 'Viman Nagar, Pune', 'Pune', 'Maharashtra', 10000, 18000, 4.5, 203, '+91-9876543215', 'bookings@lenscraft.com', ARRAY['Pre-wedding Shoots', 'Couple Photography', 'Outdoor Shoots'], false, true),
('Capture Moments', 'Photographers', 'Commercial Photography', 'Professional commercial and product photography', 'Park Street, Kolkata', 'Kolkata', 'West Bengal', 8000, 15000, 4.4, 134, '+91-9876543226', 'info@capturemoments.com', ARRAY['Product Photography', 'Commercial Shoots', 'Brand Photography'], true, true),
('Shutter Stories', 'Photographers', 'Wedding Photography', 'Candid wedding photography with artistic touch', 'Residency Road, Bangalore', 'Bangalore', 'Karnataka', 14000, 24000, 4.7, 189, '+91-9876543227', 'bookings@shutterstories.com', ARRAY['Candid Photography', 'Wedding Albums', 'Destination Weddings'], true, true),

-- DJ Services
('Beat Masters DJ', 'DJ', 'Wedding DJ', 'Professional DJ services for weddings and parties', 'T. Nagar, Chennai', 'Chennai', 'Tamil Nadu', 8000, 15000, 4.7, 187, '+91-9876543216', 'info@beatmasters.com', ARRAY['Wedding DJ', 'Sound System', 'Lighting'], true, true),
('Rhythm & Bass', 'DJ', 'Club DJ', 'High-energy DJ services for parties and clubs', 'Andheri, Mumbai', 'Mumbai', 'Maharashtra', 12000, 25000, 4.8, 145, '+91-9876543217', 'bookings@rhythmbass.com', ARRAY['Party DJ', 'Club Music', 'Sound Engineering'], true, true),
('Sound Waves', 'DJ', 'Corporate Events', 'Professional DJ services for corporate events', 'MG Road, Bangalore', 'Bangalore', 'Karnataka', 10000, 20000, 4.6, 134, '+91-9876543218', 'contact@soundwaves.com', ARRAY['Corporate Events', 'Background Music', 'Announcements'], false, true),

-- Wedding Planners
('Dream Weddings', 'Wedding', 'Full Service Wedding Planning', 'Complete wedding planning and coordination services', 'Banjara Hills, Hyderabad', 'Hyderabad', 'Telangana', 50000, 150000, 4.9, 87, '+91-9876543219', 'info@dreamweddings.com', ARRAY['Wedding Planning', 'Venue Selection', 'Vendor Coordination'], true, true),
('Royal Events', 'Wedding', 'Destination Weddings', 'Luxury destination wedding planning services', 'Sarjapur Road, Bangalore', 'Bangalore', 'Karnataka', 100000, 300000, 4.8, 56, '+91-9876543220', 'royal@royalevents.com', ARRAY['Destination Weddings', 'Luxury Planning', 'International Venues'], true, true),

-- Mehandi Artists
('Henna Artistry', 'Mehandi', 'Bridal Mehandi', 'Traditional and contemporary bridal mehandi designs', 'Saket, New Delhi', 'New Delhi', 'Delhi', 3000, 8000, 4.7, 245, '+91-9876543221', 'bookings@hennaartistry.com', ARRAY['Bridal Mehandi', 'Arabic Designs', 'Traditional Patterns'], true, true),
('Mehandi Magic', 'Mehandi', 'Party Mehandi', 'Quick and beautiful mehandi for parties and functions', 'Deccan, Pune', 'Pune', 'Maharashtra', 2000, 5000, 4.5, 189, '+91-9876543222', 'info@mehandimagic.com', ARRAY['Party Mehandi', 'Simple Designs', 'Group Bookings'], false, true),

-- Musicians
('Classical Strings', 'Musicians', 'Traditional Music', 'Traditional Indian classical music for weddings', 'Mylapore, Chennai', 'Chennai', 'Tamil Nadu', 5000, 12000, 4.6, 178, '+91-9876543223', 'contact@classicalstrings.com', ARRAY['Classical Music', 'Wedding Songs', 'Live Performances'], false, true),
('Bollywood Beats', 'Musicians', 'Contemporary Music', 'Contemporary and Bollywood music performances', 'Linking Road, Mumbai', 'Mumbai', 'Maharashtra', 8000, 18000, 4.8, 156, '+91-9876543224', 'bookings@bollywoodbeats.com', ARRAY['Bollywood Music', 'Live Band', 'Acoustic Sets'], true, true); 