/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
public class TestOnCreateTransactionalInputRecords {
    
    public static User createUser(String alias, String FirstName, String lastName, String email,String DeveloperName, Boolean IntroductionNotification, Boolean ExclusionNotification, String username){
        
        Profile p = [Select Id from Profile where Name=:'System Administrator'];
        UserRole r = new UserRole(DeveloperName = DeveloperName, Name = 'MyCustomRole');
		insert r;
        
        User u = new User(UserRoleId = r.Id, Alias = alias, Email=email,EmailEncodingKey='UTF-8',FirstName = FirstName, LastName=lastName, LanguageLocaleKey='en_US', LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', UserName=username, Receive_Introduction_Notification__c = IntroductionNotification, Receive_Exit_Self_Exclusion_Notification__c = ExclusionNotification);
        insert u;
        return u;
    }
    
    public static Brand__c createBrand(String brandName, String brandIdPlat){
        
        Brand__c b = new Brand__c(Name =brandName, Brand_ID_Platform__c = brandIdPlat);
        
		insert b;
		return b;        
    }
    
    public static Country__c createCountry(String countryName, String CountryCode){
        
        Country__c c = new Country__c(Name =countryName, Country_Code__c = CountryCode);
        
		insert c;
		return c;        
    }
    
    @isTest
    public static void testContactFound() {
        Test.startTest();
        
        Brand__c nb = new Brand__c();
        User u = new User();
        Country__c country = new Country__c();
        
        u = createUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testclass@betssongroup.com');
        
        System.runAs(u){
           nb = createBrand('NordicBet', '23');
           country = createCountry('Finland', 'FI');
            
            //Brand__c nb = [SELECT Id FROM Brand__c WHERE Name = 'NordicBet'];
            //Country__c country = [SELECT Id FROM Country__c WHERE Name='Finland'];
            
            KAM_Profile__c kp = new KAM_Profile__c ();
            kp.KAM__c = u.ID;
            kp.Start_Date__c = Date.today();
            kp.Manage_VIP_Customers__c = true;
            kp.Manage_VIP_Key_Account_Customers__c = true;
            kp.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
            insert kp;
            
            KAM_Profile_Brand__c kpb = new KAM_Profile_Brand__c();
            kpb.Brand__c = nb.Id;
            kpb.KAM_Profile__c = kp.Id;
            insert kpb; 
            
            KAM_Profile_Country__c kpc = new KAM_Profile_Country__c();
            kpc.Country__c = country.Id;
            kpc.KAM_Profile__c = kp.Id;
            insert kpc;
            
            Contact c= new Contact();
            c.FirstName = 'Test';
            c.LastName = 'ABC';
            c.Brand_Name__c = nb.Id;
            c.Country__c = country.Id;
            c.OwnerId = u.ID;
            c.KAM_Profile__c =kp.Id;
            c.Value_Segment__c = 'VIP_KeyAccount';
            c.Is_Managed__c = true;
            c.customerGuid__c = 'C2204D72-063C-4A7D-8F4D-1BD832921E08';
            c.RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
            insert c; 
            
            Transactional_Input__c tr = new Transactional_Input__c();
            tr.Brand__c = nb.id;
            tr.Brand_Id__c= '23';
            tr.CountryCode__c = 'FI';
            tr.Customer_GUID__c = 'C2204D72-063C-4A7D-8F4D-1BD832921E08';
            tr.Value_Segment__c = 'VIP_KeyAccount';
            tr.Type__c='Big Winners';
            tr.Euro_Win_Amount__c =23.00;
            insert tr;
            
            Test.stopTest();
            
            Transactional_Input__c tcon = [SELECT Id, OwnerId, Contact__c, Brand__c, Country__c FROM Transactional_Input__c WHERE Id = : tr.Id];
            System.AssertEquals(tcon.OwnerId, u.ID);
            System.AssertEquals(tcon.Brand__c, nb.Id);
            System.AssertEquals(tcon.Country__c,country.Id);
            System.AssertEquals(tcon.Contact__c,c.Id);
        }
    }
    
    @isTest
    public static void testMissingBrand() {
        Test.startTest();
        
        Brand__c nb = new Brand__c();
        User u = new User();
        Country__c country = new Country__c();
        
        u = createUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testclass@betssongroup.com');
        
        System.runAs(u){
           nb = createBrand('NordicBet', '23');
           country = createCountry('Finland', 'FI');
        
        //Brand__c nb = [SELECT Id FROM Brand__c WHERE Name = 'NordicBet'];
        //Country__c country = [SELECT Id FROM Country__c WHERE Name='Finland'];

        KAM_Profile__c kp = new KAM_Profile__c ();
        kp.KAM__c = u.ID;
        kp.Start_Date__c = Date.today();
        kp.Manage_VIP_Customers__c = true;
        kp.Manage_VIP_Key_Account_Customers__c = true;
        kp.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
        insert kp;
        
        KAM_Profile_Brand__c kpb = new KAM_Profile_Brand__c();
        kpb.Brand__c = nb.Id;
        kpb.KAM_Profile__c = kp.Id;
        insert kpb; 
                
        KAM_Profile_Country__c kpc = new KAM_Profile_Country__c();
        kpc.Country__c = country.Id;
        kpc.KAM_Profile__c = kp.Id;
        insert kpc;
       
        Contact c= new Contact();
        c.FirstName = 'Test';
        c.LastName = 'ABC';
        c.Brand_Name__c = nb.Id;
        c.Country__c = country.Id;
        c.OwnerId = u.ID;
        c.KAM_Profile__c =kp.Id;
        c.Value_Segment__c = 'VIP_KeyAccount';
        c.Is_Managed__c = true;
        c.customerGuid__c = 'C2524D72-063C-4A7D-8F4D-1BD832921E08';
        c.RecordTypeId= Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
        insert c;
        
        Transactional_Input__c tr = new Transactional_Input__c();
            tr.Brand__c = nb.id;
            tr.Brand_Id__c= '23';
            tr.CountryCode__c = 'FI';
            tr.Customer_GUID__c = 'C2204D72-063C-4A7D-8F4D-1BD832921E08';
            tr.Value_Segment__c = 'VIP_KeyAccount';
            tr.Type__c='Big Winners';
            tr.Euro_Win_Amount__c =23.00;
            insert tr;
        
        Test.stopTest(); 

        Transactional_Input__c tcon = [SELECT Id, OwnerId, Contact__c, Brand__c, Country__c FROM Transactional_Input__c WHERE Id = : tr.Id];
        System.AssertEquals(tcon.OwnerId, u.ID);
            
        }
    }
    
    @isTest
    public static void testContactNotFound() {
        Test.startTest();
        
        Brand__c nb = new Brand__c();
        User u = new User();
        Country__c country = new Country__c();
        
        u = createUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testclass@betssongroup.com');
        
        System.runAs(u){
           nb = createBrand('NordicBet', '23');
           country = createCountry('Finland', 'FI');
        
            //Brand__c nb = [SELECT Id FROM Brand__c WHERE Name = 'NordicBet'];
            //Country__c country = [SELECT Id FROM Country__c WHERE Name='Finland'];
    
            KAM_Profile__c kp = new KAM_Profile__c ();
            kp.KAM__c = u.ID;
            kp.Start_Date__c = Date.today();
            kp.Manage_VIP_Customers__c = true;
            kp.Manage_VIP_Key_Account_Customers__c = true;
            kp.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
            insert kp;
            
            KAM_Profile_Brand__c kpb = new KAM_Profile_Brand__c();
            kpb.Brand__c = nb.Id;
            kpb.KAM_Profile__c = kp.Id;
            insert kpb; 
                    
            KAM_Profile_Country__c kpc = new KAM_Profile_Country__c();
            kpc.Country__c = country.Id;
            kpc.KAM_Profile__c = kp.Id;
            insert kpc;
                   
            Transactional_Input__c tr = new Transactional_Input__c();
            tr.Brand_Id__c= '23';
            tr.CountryCode__c = 'FI';
            tr.Customer_GUID__c = '12345-063C-4A7D-8F4D-1BD832921E08';
            tr.Value_Segment__c = 'VIP_KeyAccount';
            tr.Type__c='Big Winners';
            tr.Euro_Win_Amount__c =23.00;
    
            insert tr; 
            
            Test.stopTest(); 
    
            Transactional_Input__c tcon = [SELECT Id, OwnerId, Contact__c, Brand__c, Country__c FROM Transactional_Input__c WHERE Id = : tr.Id];
            System.AssertEquals(tcon.OwnerId,u.ID);
            System.AssertEquals(tcon.Brand__c, nb.Id);
            System.AssertEquals(tcon.Country__c,country.Id);
            
            List<Task> t = [SELECT Id FROM Task WHERE Subject='Big Winner: Non-VIP Customer (12345-063C-4A7D-8F4D-1BD832921E08) has just had a big win!' AND CreatedDate = TODAY];
            System.AssertEquals(t.size(), 0);
         
        }
        
    }
}