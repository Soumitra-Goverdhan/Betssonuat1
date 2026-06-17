@isTest
public class KAMProfileCountryUpdatesTest {
    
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
    public static void testInsert(){
        
        Test.startTest();
        Country__c c = new Country__c();
        User u = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testerclass@betssongroup.com');
        
        System.runAs(u){
            c = createCountry('Germany');
            try{
                KAM_Profile__c kp = new KAM_Profile__c();
                kp.KAM__c = u.id;
                kp.Start_Date__c = Date.today();
                kp.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
                insert kp;
            
                //Country__c c = createCountry('Germany');
                        
                KAM_Profile_Country__c kpc = new KAM_Profile_Country__c();
                kpc.Country__c = c.Id;
                kpc.KAM_Profile__c = kp.Id;
                insert kpc;
                
                KAM_Profile_Country__c kpc2 = new KAM_Profile_Country__c();
                kpc2.Country__c = c.Id;
                kpc2.KAM_Profile__c = kp.Id;
                insert kpc2;
                
            }catch(Exception e){
                System.Assert(e.getMessage().contains('This Country has already been assigned to this KAM Profile'));      
            } 
        }
        
        Test.stopTest();
    }
    
    @isTest
    public static void testDeleteBAM(){
        
        Test.startTest();
        
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        Brand__c brandBetsson = new Brand__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile_Brand__c KAMDylanBrand = new KAM_Profile_Brand__c();
        KAM_Profile_Country__c KAMDylanCountry = new KAM_Profile_Country__c();
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            countryMalta = createCountry('Malta');
        	brandRaceBets = createBrand('Racebets');
            
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            KAMDylanCountry = createKAMProfileCountry(KAMDylan, countryMalta);
            KAMDylanBrand = createKAMProfileBrand(KAMDylan, brandRaceBets);
            Brand_Market_Assignment__c bmaDylan = createBrandMarketAssignment(KAMDylan.ID, countryMalta, brandRaceBets);
            
            
        }
        
        KAM_Profile__c KAMJohn = new KAM_Profile__c();
        
        User johnUser = createUser('jdoe', 'John','Doe','john.doe@betssongroup.com','MyCustomRole3','john.doe.testclass@betssongroup.com');
        System.runAs(johnUser){
            
            brandBetsson = createBrand('Betsson');
            
        	KAMJohn  = createKAMProfile(johnUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,True,True);
            KAM_Profile_Country__c KAMJohnCountry = createKAMProfileCountry(KAMJohn, countryMalta);
            KAM_Profile_Brand__c KAMJohnBrand = createKAMProfileBrand(KAMJohn, brandRaceBets);
            Brand_Market_Assignment__c bmaJohn = createBrandMarketAssignment(KAMJohn.ID, countryMalta, brandRaceBets);
            
            Delete KAMDylanCountry;
        }
        
        List<Brand_Market_Assignment__c> BamsDylan = [SELECT ID FROM Brand_Market_Assignment__c WHERE Country__c = :countryMalta.ID AND KAM_Profile__c = :KAMDylan.ID];
        System.assertEquals(BamsDylan.size(), 0);
        
        List<Brand_Market_Assignment__c> BamsJohn = [SELECT ID FROM Brand_Market_Assignment__c WHERE Country__c = :countryMalta.ID AND KAM_Profile__c = :KAMJohn.ID];
        System.assertEquals(BamsJohn.size(), 1);
        
        Test.stopTest();
        
    }
    
    @isTest
    public static void testDelete(){
        Test.startTest();
        Country__c country = new Country__c();
        Country__c country2 = new Country__c();
        Country__c country3 = new Country__c();
        User u = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testerclass@betssongroup.com');
        
        System.runAs(u){
            country = createCountry('United Kingdom');
            country2 = createCountry('Germany');
            country3 = createCountry('Norway');
            
            //Country__c country = [SELECT Id FROM Country__c WHERE Name = 'United Kingdom'];
            //Country__c country2 = [SELECT Id FROM Country__c WHERE Name = 'Germany'];
            //Country__c country3 = [SELECT Id FROM Country__c WHERE Name = 'Norway'];
               
            KAM_Profile__c kp = new KAM_Profile__c();
            kp.KAM__c = u.id;
            kp.Start_Date__c = Date.today();
            kp.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
            insert kp;
            
            KAM_Profile_Country__c kpc = new KAM_Profile_Country__c();
            kpc.Country__c = country.Id;
            kpc.KAM_Profile__c = kp.Id;
            insert kpc;
            
            KAM_Profile_Country__c kpc2 = new KAM_Profile_Country__c();
            kpc2.Country__c = country2.Id;
            kpc2.KAM_Profile__c = kp.Id;
            insert kpc2;
            
            KAM_Profile_Country__c kpc3 = new KAM_Profile_Country__c();
            kpc3.Country__c = country3.Id;
            kpc3.KAM_Profile__c = kp.Id;
            insert kpc3;
                    
            KAM_Profile__c kp2 = [SELECT Country__c FROM KAM_Profile__c WHERE Id = :kp.Id];         
            System.AssertEquals(kp2.Country__c, 'United Kingdom, Germany, Norway');
       
            delete kpc2;
            KAM_Profile__c kp3 = [SELECT Country__c FROM KAM_Profile__c WHERE Id = :kp.Id];         
            System.AssertEquals(kp3.Country__c, 'United Kingdom, Norway');
            
            delete kpc3;
            KAM_Profile__c kp4 = [SELECT Country__c FROM KAM_Profile__c WHERE Id = :kp.Id];         
            System.AssertEquals(kp4.Country__c, 'United Kingdom');
            
            delete kpc;
            KAM_Profile__c kp5 = [SELECT Country__c FROM KAM_Profile__c WHERE Id = :kp.Id];               
            System.AssertEquals(kp5.Country__c, null);
            
            try{
                String ChatterGroupName = [SELECT Chatter_Group__c FROM Country__c WHERE Id = :kpc.Country__c LIMIT 1].Chatter_Group__c ;
                String ChatterId = [SELECT Id FROM CollaborationGroup WHERE Name = :ChatterGroupName].Id;
                List<CollaborationGroupMember> cgm = [SELECT Id FROM CollaborationGroupMember WHERE CollaborationGroupId = :ChatterId AND MemberId = :kp.KAM__c];
                
                System.AssertEquals(cgm.size(), 0);
            }
            catch(Exception e){
                
            }
        
        }
    	Test.stopTest();
	}
}