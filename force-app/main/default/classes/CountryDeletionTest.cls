@isTest
public class CountryDeletionTest {

    public static User createUser(String alias, String FirstName, String lastName, String email,String DeveloperName, String username){
        
        Profile p = [Select Id from Profile where Name=:'System Administrator'];
        UserRole r = new UserRole(DeveloperName = DeveloperName, Name = 'MyCustomRole');
		insert r;
        
        User u = new User(UserRoleId = r.Id, Alias = alias, Email=email,EmailEncodingKey='UTF-8',FirstName = FirstName, LastName=lastName, LanguageLocaleKey='en_US', LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', UserName=username);
        insert u;
        return u;
    }
    
    public static KAM_Profile__c createKAMProfile(User u, String RecordTypeID ,Boolean ManageVIPCustomers, Boolean ManageVIPKeyAccountCustomer, Boolean ManageVIPDiamondsCustomers,Boolean active){
        
        KAM_Profile__c k = new KAM_Profile__c(KAM__c = u.ID, RecordTypeId = RecordTypeID, Manage_VIP_Customers__c = ManageVIPCustomers, Manage_VIP_Key_Account_Customers__c = ManageVIPKeyAccountCustomer, Manage_VIP_Diamonds_Customers__c = ManageVIPDiamondsCustomers, Active__c = active);
        insert k;
        return k;
    }
    
    public static Country__c createCountry(String countryName){
        
        Country__c c = new Country__c(Name =countryName);
        
		insert c;
		return c;        
    }
    
    public static Brand__c createBrand(String brandName){
        
        Brand__c b = new Brand__c(Name =brandName);
        
		insert b;
		return b;        
    }
    
    public static KAM_Profile_Country__c createKAMProfileCountry (KAM_Profile__c kp, Country__c country){
        
        KAM_Profile_Country__c kpc = new KAM_Profile_Country__c();
        kpc.Country__c = country.Id;
        kpc.KAM_Profile__c = kp.Id;
        
        insert kpc;
        return kpc;
    }
    
    public static KAM_Profile_Brand__c createKAMProfileBrand(KAM_Profile__c kp, Brand__c brand){
         
        KAM_Profile_Brand__c kbc = new KAM_Profile_Brand__c();
        kbc.Brand__c = brand.Id;
        kbc.KAM_Profile__c = kp.Id;
        
        insert kbc;
        return kbc;
    }
    
    public static Contact createContact(String lastName, String RecordTypeID, Country__c country, Brand__c brand, String valueSegment, Account a){
        
        Contact c = new Contact(LastName = lastName, Country__c = country.ID, Brand_Name__c = brand.ID, Value_Segment__c = valueSegment, RecordTypeId = RecordTypeID, AccountId = a.ID, Accept_Personal_Contact__c = 'No' );
        
        insert c;
        return c;
    }
    
    public static Account createAccount(String name, String RecordTypeID){
        
        Account a = new Account(Name = name, RecordTypeId = RecordTypeID);
        
        insert a;
        return a;
    }
    
    public static Profile_Exclusion_Rules__c createProfileExclusionRule(Country__c Country, Brand__c Brand, Boolean ExcludeVIPCustomers, Boolean ExcludeVIPKeyAccountCustomer, Boolean ExcludeVIPDiamondsCustomers){
       	
        Profile_Exclusion_Rules__c excl = new Profile_Exclusion_Rules__c(Exclude_VIP_Customers__c = ExcludeVIPCustomers ,Exclude_VIP_Key_Account_Customers__c = ExcludeVIPKeyAccountCustomer, Exclude_VIP_Diamond_Customers__c = ExcludeVIPDiamondsCustomers, Country__c= country.ID, Brand__c = brand.ID);
        insert excl;
        return excl;
    }
    
    public static KAM_Profile_Profile_Exclusion_Rules__c createKAMProfileExclusionRule(ID KAMID,Boolean active,Profile_Exclusion_Rules__c excl,Country__c Country, Brand__c Brand){

        KAM_Profile_Profile_Exclusion_Rules__c KAMExcl = new KAM_Profile_Profile_Exclusion_Rules__c(KAM_Profile__c = KAMID, Profile_Exclusion_Rules__c = excl.ID, Brand_Name__c = Brand.ID, Country_Name__c = Country.ID, active__c = True);
        
        insert KAMExcl;
        return KAMExcl;
    }
    
    public static Brand_Market_Assignment__c createBrandMarketAssignment(ID KAMID, Country__c country, Brand__c brand){
        
        Brand_Market_Assignment__c bma = new Brand_Market_Assignment__c(KAM_Profile__c = KAMID, country__c =country.ID, brand__c = brand.ID);
        
        insert bma;
        return bma;
        
    }
    
    @isTest
    public static void deleteCountryWithBams(){
        
        Test.startTest();
        
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile_Brand__c KAMDylanBrand = new KAM_Profile_Brand__c();
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            countryMalta = createCountry('Malta');
        	brandRaceBets = createBrand('Racebets');
            
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            KAM_Profile_Country__c KAMDylanCountry = createKAMProfileCountry(KAMDylan, countryMalta);
            KAMDylanBrand = createKAMProfileBrand(KAMDylan, brandRaceBets);
            Brand_Market_Assignment__c bmaDylan = createBrandMarketAssignment(KAMDylan.ID, countryMalta, brandRaceBets);
           
        }
        
        KAM_Profile__c KAMJohn = new KAM_Profile__c();
        
        User johnUser = createUser('jdoe', 'John','Doe','john.doe@betssongroup.com','MyCustomRole3','john.doe.testclass@betssongroup.com');
        System.runAs(johnUser){
            
        	KAMJohn  = createKAMProfile(johnUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,True,True);
            KAM_Profile_Country__c KAMJohnCountry = createKAMProfileCountry(KAMJohn, countryMalta);
            KAM_Profile_Brand__c KAMJohnBrand = createKAMProfileBrand(KAMJohn, brandRaceBets);
            Brand_Market_Assignment__c bmaJohn = createBrandMarketAssignment(KAMJohn.ID, countryMalta, brandRaceBets);
            
            Delete countryMalta;
        }
        
        List<Brand_Market_Assignment__c> BamsDylan = [SELECT ID FROM Brand_Market_Assignment__c WHERE Country__c = :countryMalta.ID AND KAM_Profile__c = :KAMDylan.ID];
        System.assertEquals(BamsDylan.size(), 0);
        
        List<Brand_Market_Assignment__c> BamsJohn = [SELECT ID FROM Brand_Market_Assignment__c WHERE Country__c = :countryMalta.ID AND KAM_Profile__c = :KAMJohn.ID];
        System.assertEquals(BamsJohn.size(), 0);
        
        Test.stopTest();
        
    }
    
    @isTest
    public static void deleteCountryOneBmaNoBma(){
        
        Test.startTest();
        
        Country__c countryMalta = new Country__c();
        country__c countryItaly = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        Brand__c brandBetsson = new Brand__c();
        
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile_Brand__c KAMDylanBrand = new KAM_Profile_Brand__c();
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            countryMalta = createCountry('Malta');
        	brandRaceBets = createBrand('Racebets');
            
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            KAM_Profile_Country__c KAMDylanCountry = createKAMProfileCountry(KAMDylan, countryMalta);
            KAMDylanBrand = createKAMProfileBrand(KAMDylan, brandRaceBets);
            Brand_Market_Assignment__c bmaDylan = createBrandMarketAssignment(KAMDylan.ID, countryMalta, brandRaceBets);
           
        }
        
        KAM_Profile__c KAMJohn = new KAM_Profile__c();
        
        User johnUser = createUser('jdoe', 'John','Doe','john.doe@betssongroup.com','MyCustomRole3','john.doe.testclass@betssongroup.com');
        System.runAs(johnUser){
            
            countryItaly = createCountry('Italy');
            brandBetsson = createBrand('Betsson');
            
        	KAMJohn  = createKAMProfile(johnUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,True,True);
            KAM_Profile_Country__c KAMJohnCountry = createKAMProfileCountry(KAMJohn, countryItaly);
            KAM_Profile_Brand__c KAMJohnBrand = createKAMProfileBrand(KAMJohn, brandBetsson);
            Brand_Market_Assignment__c bmaJohn = createBrandMarketAssignment(KAMJohn.ID, countryItaly, brandBetsson);
            
            Delete countryMalta;
        }
        
        List<Brand_Market_Assignment__c> BamsDylan = [SELECT ID FROM Brand_Market_Assignment__c WHERE Country__c = :countryMalta.ID AND KAM_Profile__c = :KAMDylan.ID];
        System.assertEquals(BamsDylan.size(), 0);
        
        List<Brand_Market_Assignment__c> BamsJohn = [SELECT ID FROM Brand_Market_Assignment__c WHERE Country__c = :countryItaly.ID AND KAM_Profile__c = :KAMJohn.ID];
        System.assertEquals(BamsJohn.size(), 1);
        
        Test.stopTest();
        
    }
    
    @isTest
    public static void deleteCountryNoBma(){
        
        Test.startTest();
        
        Country__c countryMalta = new Country__c();
        Country__c countryItaly = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        Brand__c brandBetsson = new Brand__c();
        
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile_Brand__c KAMDylanBrand = new KAM_Profile_Brand__c();
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            countryMalta = createCountry('Malta');
            countryItaly = createCountry('Italy');
        	brandRaceBets = createBrand('Racebets');
            brandBetsson = createBrand('Betsson');
            
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            KAM_Profile_Country__c KAMDylanCountry = createKAMProfileCountry(KAMDylan, countryMalta);
            KAMDylanBrand = createKAMProfileBrand(KAMDylan, brandBetsson);
            Brand_Market_Assignment__c bmaDylan = createBrandMarketAssignment(KAMDylan.ID, countryMalta, brandBetsson);
           
        }
        
        KAM_Profile__c KAMJohn = new KAM_Profile__c();
        
        User johnUser = createUser('jdoe', 'John','Doe','john.doe@betssongroup.com','MyCustomRole3','john.doe.testclass@betssongroup.com');
        System.runAs(johnUser){

        	KAMJohn  = createKAMProfile(johnUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,True,True);
            KAM_Profile_Country__c KAMJohnCountry = createKAMProfileCountry(KAMJohn, countryMalta);
            KAM_Profile_Brand__c KAMJohnBrand = createKAMProfileBrand(KAMJohn, brandBetsson);
            Brand_Market_Assignment__c bmaJohn = createBrandMarketAssignment(KAMJohn.ID, countryMalta, brandBetsson);
            
            Delete countryItaly;
        }
        
        List<Brand_Market_Assignment__c> BamsDylan = [SELECT ID FROM Brand_Market_Assignment__c WHERE Country__c = :countryMalta.ID AND KAM_Profile__c = :KAMDylan.ID];
        System.assertEquals(BamsDylan.size(), 1);
        
        List<Brand_Market_Assignment__c> BamsJohn = [SELECT ID FROM Brand_Market_Assignment__c WHERE Country__c = :countryMalta.ID AND KAM_Profile__c = :KAMJohn.ID];
        System.assertEquals(BamsJohn.size(), 1);
        
        Test.stopTest();
        
    }
    
}