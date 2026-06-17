@isTest
public class Techsson_PVIPConversionCheckBatch_TEST {
    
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
    
    public static Country__c createCountry(String countryName,String countryCOde){
        
        Country__c c = new Country__c(Name =countryName,Country_Code__c=countryCOde);
        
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
    
    
    public static Contact createContact(String lastName, String RecordTypeID, Country__c country, Brand__c brand, String valueSegment,String monthlySegment, Account a){
        
        Contact c = new Contact(LastName = lastName, Country__c = country.ID, Brand_Name__c = brand.ID, Value_Segment__c = valueSegment,Monthly_Segment__c=monthlySegment, RecordTypeId = RecordTypeID, AccountId = a.ID, Accept_Personal_Contact__c = 'No',customerGuid__c=(lastName+String.valueOf(System.now())) );
        if(RecordTypeID == Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId()){
            c.Managed_PVIP__c = true;
            
            c.Monthly_Segment__c ='VIP_DIAMOND';
            c.customerGuid__c ='5D775042-32DB-47D7-947C-31B5BB16DE46';
            c.First_Deposit_Date__c = Date.today().addMonths(-3);
            c.PVIP_Steps_Completed__c =true;
            c.Managed_PVIP__c = true;
        }
        insert c;
        return c;
    }
    
    public static Contact createContact1(String lastName, String RecordTypeID, Country__c country, Brand__c brand, String valueSegment,String monthlySegment, Account a){
        
        Contact c = new Contact(LastName = lastName, Country__c = country.ID, Brand_Name__c = brand.ID, Value_Segment__c = valueSegment,Monthly_Segment__c=monthlySegment, RecordTypeId = RecordTypeID, AccountId = a.ID, Accept_Personal_Contact__c = 'No',customerGuid__c=(lastName+String.valueOf(System.now())) );
        if(RecordTypeID == Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId()){
            c.Managed_PVIP__c = true;
            
            c.Monthly_Segment__c ='VIP_DIAMOND';
            c.customerGuid__c ='5D775042-38DB-47D7-947C-31B5BB16DE46';
            c.First_Deposit_Date__c = Date.today().addMonths(-1);
            c.PVIP_Steps_Completed__c =true;
            c.Managed_PVIP__c = true;
        }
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
    public static void successfulConversionMoreThan3MonthOld(){
        
        Test.startTest();
        
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        Brand__c brandBetsson = new Brand__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            countryMalta = createCountry('Peru','PE');
            brandRaceBets = createBrand('Betsson');
            
            KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,False,true,True);
            KAM_Profile_Country__c KAMDylanCountry = createKAMProfileCountry(KAMDylan, countryMalta);
            KAM_Profile_Brand__c KAMDylanBrand = createKAMProfileBrand(KAMDylan, brandRaceBets);
            Brand_Market_Assignment__c bmaDylan = createBrandMarketAssignment(KAMDylan.ID, countryMalta, brandRaceBets);
            
            System.debug('KAMDylan: '+KAMDylan);
            System.debug('bmaDylan: '+bmaDylan);
        }
        
        KAM_Profile__c KAMJohn = new KAM_Profile__c();
        
        User johnUser = createUser('jdoe', 'John','Doe','john.doe@betssongroup.com','MyCustomRole3','john.doe.testclass@betssongroup.com');
        System.runAs(johnUser){
            
            //brandBetsson = createBrand('Betsson');
            
            KAMJohn  = createKAMProfile(johnUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,True,true,True);
            KAM_Profile_Country__c KAMJohnCountry = createKAMProfileCountry(KAMJohn, countryMalta);
            KAM_Profile_Brand__c KAMJohnBrand = createKAMProfileBrand(KAMJohn, brandRaceBets);
            Brand_Market_Assignment__c bmaJohn = createBrandMarketAssignment(KAMJohn.ID, countryMalta, brandRaceBets);
            
            System.debug('KAMJohn: '+KAMJohn);
            System.debug('bmaJohn: '+bmaJohn);
        } 
        
        KAM_Profile__c KAMTasha = new KAM_Profile__c();
        
        User tashaUser = createUser('tgre', 'Tashs','Gre','tasha.gre@betssongroup.com','MyCustomRole4','tasha.gre.testclass@betssongroup.com');
        System.runAs(tashaUser){
            
            KAMTasha  = createKAMProfile(tashaUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,True,True);
            KAM_Profile_Country__c KAMTashaCountry = createKAMProfileCountry(KAMTasha, countryMalta);
            KAM_Profile_Brand__c KAMTashaBrand = createKAMProfileBrand(KAMTasha, brandRaceBets);
            Brand_Market_Assignment__c bmaTasha = createBrandMarketAssignment(KAMTasha.ID, countryMalta, brandRaceBets);
            
            System.debug('KAMTasha: '+KAMTasha);
            System.debug('bmaTashas: '+bmaTasha);
        }
        
        Betsson_TEST_Utilities.customSettings_CentralCRM();
        Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
        User t_ccrm = new User(Id=ccrm_settings.UserID__c);
        Contact c1 = new Contact();
        Contact c2 = new Contact();
        
        System.runAs(t_ccrm){
            KAM_Profile__c KAMt_ccrm  = createKAMProfile(t_ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            System.debug('t_ccrm ID: '+t_ccrm.Id);
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            c1 = createContact('Test1',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId(),countryMalta, brandRaceBets,'VIP_DIAMOND','VIP_DIAMOND',a);
            //c2 = createContact('Test2',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId(),countryMalta, brandRaceBets,'VIP_DIAMOND','VIP_DIAMOND',a);
            //User t_ccrmID = [SELECT ID FROM User WHERE Name =: 'Central CRM API'][[SELECT ID FROM User WHERE Name =: 'Central CRM API'].size()-1];
          	   
            //List<ID> contactid = new List<ID>{c.ID,c1.ID,c2.ID};
            //Betsson_Contact_Assignment_SVC.assignOwnerAndKAMs(contactid); 
        
        }
         Techsson_PVIPConversionCheckBatch bca_batch=new Techsson_PVIPConversionCheckBatch();
                Database.executeBatch(bca_batch);

        /* Contact cont1 = [SELECT ownerID,KAM_Profile__c From Contact WHERE ID =: c1.ID];
        
        System.assertEquals(cont1.ownerID, johnUser.ID);
        System.assertEquals(cont1.KAM_Profile__c , KAMJohn.ID);
        
        Contact cont2 = [SELECT ownerID,KAM_Profile__c From Contact WHERE ID =: c2.ID];
        
        System.assertEquals(cont2.ownerID, tashaUser.ID);
        System.assertEquals(cont2.KAM_Profile__c , KAMTasha.ID);
        */
        Test.stopTest();
    }
    
    @isTest
    public static void successfulConversion1MonthOld(){
        
        Test.startTest();
        
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        Brand__c brandBetsson = new Brand__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            countryMalta = createCountry('Peru','PE');
            brandRaceBets = createBrand('Betsson');
            
            KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,False,true,True);
            KAM_Profile_Country__c KAMDylanCountry = createKAMProfileCountry(KAMDylan, countryMalta);
            KAM_Profile_Brand__c KAMDylanBrand = createKAMProfileBrand(KAMDylan, brandRaceBets);
            Brand_Market_Assignment__c bmaDylan = createBrandMarketAssignment(KAMDylan.ID, countryMalta, brandRaceBets);
            
            System.debug('KAMDylan: '+KAMDylan);
            System.debug('bmaDylan: '+bmaDylan);
        }
        
        KAM_Profile__c KAMJohn = new KAM_Profile__c();
        
        User johnUser = createUser('jdoe', 'John','Doe','john.doe@betssongroup.com','MyCustomRole3','john.doe.testclass@betssongroup.com');
        System.runAs(johnUser){
            
            //brandBetsson = createBrand('Betsson');
            
            KAMJohn  = createKAMProfile(johnUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,True,true,True);
            KAM_Profile_Country__c KAMJohnCountry = createKAMProfileCountry(KAMJohn, countryMalta);
            KAM_Profile_Brand__c KAMJohnBrand = createKAMProfileBrand(KAMJohn, brandRaceBets);
            Brand_Market_Assignment__c bmaJohn = createBrandMarketAssignment(KAMJohn.ID, countryMalta, brandRaceBets);
            
            System.debug('KAMJohn: '+KAMJohn);
            System.debug('bmaJohn: '+bmaJohn);
        } 
        
        KAM_Profile__c KAMTasha = new KAM_Profile__c();
        
        User tashaUser = createUser('tgre', 'Tashs','Gre','tasha.gre@betssongroup.com','MyCustomRole4','tasha.gre.testclass@betssongroup.com');
        System.runAs(tashaUser){
            
            KAMTasha  = createKAMProfile(tashaUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,True,True);
            KAM_Profile_Country__c KAMTashaCountry = createKAMProfileCountry(KAMTasha, countryMalta);
            KAM_Profile_Brand__c KAMTashaBrand = createKAMProfileBrand(KAMTasha, brandRaceBets);
            Brand_Market_Assignment__c bmaTasha = createBrandMarketAssignment(KAMTasha.ID, countryMalta, brandRaceBets);
            
            System.debug('KAMTasha: '+KAMTasha);
            System.debug('bmaTashas: '+bmaTasha);
        }
        
        Betsson_TEST_Utilities.customSettings_CentralCRM();
        Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
        User t_ccrm = new User(Id=ccrm_settings.UserID__c);
        Contact c1 = new Contact();
        Contact c2 = new Contact();
        
        System.runAs(t_ccrm){
            KAM_Profile__c KAMt_ccrm  = createKAMProfile(t_ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            System.debug('t_ccrm ID: '+t_ccrm.Id);
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            c1 = createContact1('Test1',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId(),countryMalta, brandRaceBets,'VIP_DIAMOND','VIP_DIAMOND',a);
            //c2 = createContact('Test2',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId(),countryMalta, brandRaceBets,'VIP_DIAMOND','VIP_DIAMOND',a);
            //User t_ccrmID = [SELECT ID FROM User WHERE Name =: 'Central CRM API'][[SELECT ID FROM User WHERE Name =: 'Central CRM API'].size()-1];
          	   
            //List<ID> contactid = new List<ID>{c.ID,c1.ID,c2.ID};
            //Betsson_Contact_Assignment_SVC.assignOwnerAndKAMs(contactid); 
        
        }
         Techsson_PVIPConversionCheckBatch bca_batch=new Techsson_PVIPConversionCheckBatch();
                Database.executeBatch(bca_batch);

        /* Contact cont1 = [SELECT ownerID,KAM_Profile__c From Contact WHERE ID =: c1.ID];
        
        System.assertEquals(cont1.ownerID, johnUser.ID);
        System.assertEquals(cont1.KAM_Profile__c , KAMJohn.ID);
        
        Contact cont2 = [SELECT ownerID,KAM_Profile__c From Contact WHERE ID =: c2.ID];
        
        System.assertEquals(cont2.ownerID, tashaUser.ID);
        System.assertEquals(cont2.KAM_Profile__c , KAMTasha.ID);
        */
        Test.stopTest();
    }
}