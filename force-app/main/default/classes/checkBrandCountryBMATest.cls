@isTest
public class checkBrandCountryBMATest {
    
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
    public static void assignedCountryBrand(){
        
        Test.startTest();
        
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        Brand_Market_Assignment__c bmaDylan = new Brand_Market_Assignment__c();
        
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile_Brand__c KAMDylanBrand = new KAM_Profile_Brand__c();
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            countryMalta = createCountry('Malta');
        	brandRaceBets = createBrand('Racebets');
            
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            KAM_Profile_Country__c KAMDylanCountry = createKAMProfileCountry(KAMDylan, countryMalta);
            KAMDylanBrand = createKAMProfileBrand(KAMDylan, brandRaceBets);
            bmaDylan = createBrandMarketAssignment(KAMDylan.ID, countryMalta, brandRaceBets);
           
        }
        
        KAM_Profile__c KAMNumber = [SELECT Name FROM KAM_Profile__c WHERE ID =: bmaDylan.KAM_Profile__c];
        String name = KAMNumber.Name+' '+brandRaceBets.Name+' '+countryMalta.Name;
        
        Brand_Market_Assignment__c bma = [SELECT Brand_Market_Assignment_Name__c FROM Brand_Market_Assignment__c WHERE ID = :bmaDylan.ID];  
        system.assertEquals(bma.Brand_Market_Assignment_Name__c ,name );
        
        Test.stopTest();
    }
    
    @isTest
    public static void countryNotAssigned(){
        
        Test.startTest();
        
        Country__c countryMalta = new Country__c();
        Country__c countryItaly = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        Brand_Market_Assignment__c bmaDylan = new Brand_Market_Assignment__c();
        
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile_Brand__c KAMDylanBrand = new KAM_Profile_Brand__c();
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            countryItaly = createCountry('Italy');
            countryMalta = createCountry('Malta');
        	brandRaceBets = createBrand('Racebets');
                        
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            KAM_Profile_Country__c KAMDylanCountry = createKAMProfileCountry(KAMDylan, countryMalta);
            KAMDylanBrand = createKAMProfileBrand(KAMDylan, brandRaceBets);
            
            
            try{
            	bmaDylan = createBrandMarketAssignment(KAMDylan.ID, countryItaly, brandRaceBets);
            }catch(Exception e){
                System.assertEquals(e.getMessage(), 'Insert failed. First exception on row 0; first error: FIELD_CUSTOM_VALIDATION_EXCEPTION, Country not assigned to KAM. Countries available are: (Malta): []');
            }
        }
        
        Test.stopTest();
    }
    
    @isTest
    public static void brandNotAssigned(){
        
        Test.startTest();
        
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        Brand__c brandBetsson = new Brand__c();
        Brand_Market_Assignment__c bmaDylan = new Brand_Market_Assignment__c();
        
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            countryMalta = createCountry('Malta');
        	brandRaceBets = createBrand('Racebets');
            brandBetsson = createBrand('Betsson');
                        
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            KAM_Profile_Country__c KAMDylanCountry = createKAMProfileCountry(KAMDylan, countryMalta);
            KAM_Profile_Brand__c KAMDylanBrand = createKAMProfileBrand(KAMDylan, brandRaceBets);
			            
            try{
            	bmaDylan = createBrandMarketAssignment(KAMDylan.ID, countryMalta, brandBetsson);
            }catch(Exception e){
                System.assertEquals(e.getMessage(), 'Insert failed. First exception on row 0; first error: FIELD_CUSTOM_VALIDATION_EXCEPTION, Brand not assigned to KAM. Brands available are: (Racebets): []');
            }
        }
        
        Test.stopTest();
    }
    
}