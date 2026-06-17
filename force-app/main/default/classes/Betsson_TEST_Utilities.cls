@isTest
public with sharing class Betsson_TEST_Utilities {
    public static Contact getContact(String firstName, String lastName, Brand__c brand, Boolean isManaged, String email, String RecordTypeID, Account a){       
        Contact c = new Contact(FirstName = firstName, LastName = lastName, Brand_Name__c = brand.ID, Is_Managed__c = isManaged, Email = email, RecordTypeId = RecordTypeID,AccountId = (a != null ? a.ID:null),Accept_Personal_Contact__c = 'Yes');
        //c.ZecureContact__c=false;
        c.First_Deposit_Date__c=null;
        c.KAM_Removal_TimeStamp__c=null;
        return c;
    }
    public static User createUser(String alias, String FirstName, String lastName, String email,String DeveloperName, String username){
        
        Profile p = [Select Id from Profile where Name=:'System Administrator'];
        UserRole r = new UserRole(DeveloperName = DeveloperName, Name = DeveloperName);
        insert r;
        
        User u = new User(UserRoleId = r.Id, Alias = alias, Email=email,EmailEncodingKey='UTF-8',FirstName = FirstName, LastName=lastName, LanguageLocaleKey='en_US', LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', UserName=username);
        insert u;
        return u;
    }
    public static User getUser(String alias, String FirstName, String lastName, String email,String DeveloperName,Boolean IntroductionNotification, Boolean ExclusionNotification, String username){
        
        Profile p = [Select Id from Profile where Name=:'System Administrator'];
        
        User u = new User(Alias = alias, Email=email,Receive_Introduction_Notification__c = IntroductionNotification, Receive_Exit_Self_Exclusion_Notification__c = ExclusionNotification,EmailEncodingKey='UTF-8',FirstName = FirstName, LastName=lastName, LanguageLocaleKey='en_US', LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', UserName=username);
        
        return u;
    }
    Public static KAM_Profile__c createKAMProfile(User u, String RecordTypeID ,Boolean ManageVIPCustomers, Boolean ManageVIPKeyAccountCustomer, Boolean ManageVIPDiamondsCustomers, Boolean active){
        
        KAM_Profile__c k = new KAM_Profile__c(
            KAM__c = u.Id,
            RecordTypeId = RecordTypeID,
            Manage_VIP_Customers__c = ManageVIPCustomers,
            Manage_VIP_Key_Account_Customers__c = ManageVIPKeyAccountCustomer,
            Manage_VIP_Diamonds_Customers__c = ManageVIPDiamondsCustomers,
            Active__c = active
        );
        
        insert k;
        return k;
    }
    public static void customSettings_CentralCRM(){
        String uniqueId = 'UID' + System.currentTimeMillis() + String.valueOf(Math.abs(Crypto.getRandomLong()));
        User t_ccrm = createUser('t_ccrm','Central CRM','API','test@live.com',uniqueId,'test.testclass@live.com');
        System.runAs(t_ccrm){
            KAM_Profile__c KAMt_ccrm  = createKAMProfile(t_ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
            ccrm_settings.UserID__c=t_ccrm.Id;
            ccrm_settings.KAMProfileID__c=KAMt_ccrm.Id;
            
            upsert ccrm_settings;
        }
    }
    
    public static Country__c createCountry(String countryName,String countryCOde){
        
        Country__c c = new Country__c(Name =countryName,Country_Code__c=countryCOde);
        
        insert c;
        return c;        
    }
    
    public static Brand__c createBrand(String brandName,String brandType){
        
        Brand__c b = new Brand__c(Name =brandName,CompoundKey__c=brandName.toUpperCase());
       
        if(brandType=='Zecure'){
            b.isZecureBrand__c=true;
            b.Brand_Group__c='ZECURE';
        }else{
            b.isZecureBrand__c=false;
            b.Brand_Group__c='TECHSSON';
        }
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
        if(RecordTypeID == Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId())c.Managed_PVIP__c = true;
        c.First_Deposit_Date__c=null;
        c.KAM_Removal_TimeStamp__c=null;
        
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
    public static AssignmentRule__c createMonthlySegmentAssignmentRule(KAM_Profile__c KAM, Country__c country, Brand__c brand,String segValue){
        String segType='MONTHLY';  
        String identifier =(country.Country_Code__c + '-' + brand.CompoundKey__c + '-' + segType + '-' + segValue).toUpperCase();
        AssignmentRule__c ar = new AssignmentRule__c(KAM_Profile__c = KAM.ID, country__c =country.ID, brand__c = brand.ID,Status__c='ACTIVE');  
        ar.CompoundKey__c=(identifier+'-'+KAM.Name).toUpperCase();
        ar.KAM_Profile_Identifier__c=identifier;
        ar.SegmentValue__c=segValue;
        ar.RuleType__c='VIP';
        System.debug('ar.KAM_Profile_Identifier__c******'+ar.KAM_Profile_Identifier__c);
        System.debug('ar.CompoundKey__c******'+ar.CompoundKey__c);
        upsert ar CompoundKey__c;

        return ar;       
    }
}