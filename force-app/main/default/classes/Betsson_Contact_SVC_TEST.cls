/* 
About
------
Description: Test class to cover the scenarios implemented in class Betsson_Contact_SVC.
Created Date: Oct 2022

History
-------
Created : Oct 2022 Jyothirmai M

*/
@isTest
public class Betsson_Contact_SVC_TEST {

    
    public static testmethod void TestNewBrandAccountTrue(){ 
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla11ss@betssongroup.com');
        insert u1;
        User u2 = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard1','Tasha.Attard1@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla22ss@betssongroup.com');
        insert u2;
        Brand__c brand=new Brand__c();
        System.runAs(u1){ 
            brand=Betsson_TEST_Utilities.createBrand('NordicBetTest',null);
            
            Account a=new Account(Name = 'Test',Email__c='test@test.com', RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            insert a;
                    
            contact c1= Betsson_TEST_Utilities.getContact('Madeleine', 'Test Markne', brand, true, 'test@test.com', Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),a);
            c1.OwnerId=u1.Id;
            insert c1;
            
            System.runAs(u2){
                contact c2=Betsson_TEST_Utilities.getContact('Madeleine2', 'Test Markne', brand, true, 'test@test.com', Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),a);
                c2.OwnerId=u2.Id;
                insert c2;
            }
        }
        Betsson_TEST_Utilities.customSettings_CentralCRM();
        Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
        User t_ccrm = new User(Id=ccrm_settings.UserID__c);
        System.runAs(t_ccrm){
            
            contact c3= Betsson_TEST_Utilities.getContact('Madeleine', 'Test Markne', brand, true, 'test@test.com', Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),null);
            insert c3;
        }
        Test.stopTest();  
	}
    public static testmethod void TestSetAccountOnContact(){
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla11ss@betssongroup.com');
        insert u1;
        Brand__c NordicBetTest;
        System.runAs(u1){
            NordicBetTest =Betsson_TEST_Utilities.createBrand('NordicBetTest',null);
            
        } 
        Betsson_TEST_Utilities.customSettings_CentralCRM();
        Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
        User t_ccrm = new User(Id=ccrm_settings.UserID__c);
        System.runAs(t_ccrm){
            Contact c = Betsson_TEST_Utilities.getContact('Madeleine', 'Test Markne', NordicBetTest, true, 'example@betssongroup.com', Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),null);
            insert c;
        }
        Test.stopTest();
    }
    public static testmethod void TestNewBrandAccountFalse(){

        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla11ss@betssongroup.com');
        insert u1;
        Brand__c NordicBetTest;
        System.runAs(u1){
            NordicBetTest =Betsson_TEST_Utilities.createBrand('NordicBetTest',null);
            
        }	
        Betsson_TEST_Utilities.customSettings_CentralCRM();
        Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
        User t_ccrm = new User(Id=ccrm_settings.UserID__c);
        System.runAs(t_ccrm){
            Contact c = Betsson_TEST_Utilities.getContact('Madeleine', 'Test Markne', NordicBetTest, true, 'example@betssongroup.com', Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),null);
            insert c;
        }
        Test.stopTest();
    }  
    public static testmethod void testIntroductionTasks() {
        Test.startTest();
        
        User ccrm = Betsson_TEST_Utilities.getUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1',false,false,'test.testcl33ass@live.com');
        User u = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla22ss@betssongroup.com');
        insert u;
        User u2 = Betsson_TEST_Utilities.getUser('TA', 'Tasha1','Attard1','Tasha.Attardghhg@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testclas11s@betssongroup.com');
        insert u2;
        Betsson_TEST_Utilities.customSettings_CentralCRM();
        Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
        User t_ccrm = new User(Id=ccrm_settings.UserID__c);
        System.runAs(u){
           Brand__c NordicBetTest =Betsson_TEST_Utilities.createBrand('NordicBetTest',null);
            Country__c country=new Country__c(Name ='Malta');
            country.Country_Code__c='MT';
            insert country;
           
            Account a=new Account(Name = 'Test', RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
        	insert a;
                    
            Contact c = new Contact(LastName = 'Test - WARNING',Is_VIP__c = true,Brand_Name__c = NordicBetTest.Id,Country__c = country.ID,Is_Managed__c = true,KAM_Status__c = 'Warning',OwnerId = u.Id,AccountId = a.Id,User_Account_Status__c = 'Active');
            c.RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
            c.Email = 'tasha.attard@betssongroup.com';
            c.customerGuid__c = 'testCampaign123456';
            insert c;
            
			c.Value_Segment__c = 'VIP_Diamond';            
            c.OwnerId = u2.Id;
            update c;       
        }
        
        Test.stopTest();
    }
     public static testmethod void test_createTasksOn_VIP_ContactOwnwerChange() {
        Test.startTest();
        
        User ccrm = Betsson_TEST_Utilities.getUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1',false,false,'test.testcl33ass@live.com');
        insert ccrm;
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla22ss@betssongroup.com');
        insert u1;
        System.runAs(ccrm){
        	KAM_Profile__c KAMCCRM  = Betsson_TEST_Utilities.createKAMProfile(ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
        }
        System.runAs(u1){
            Brand__c b = Betsson_TEST_Utilities.createBrand('NordicBetTest',null);           
            
            Country__c country = new Country__c(Name ='Malta'); 
            country.Country_Code__c='MT';
			insert country;
           
            Account a=new Account(Name = 'Test', RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
        	insert a;
            
            Contact c = new Contact(LastName = 'Test - WARNING',Is_VIP__c = true,Brand_Name__c = b.Id,Country__c = country.id,Is_Managed__c = true,KAM_Status__c = 'Warning',OwnerId = u1.Id,AccountId = a.Id,User_Account_Status__c = 'Active');
            c.RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
            c.Email = 'tasha.attard@betssongroup.com';
            c.customerGuid__c = 'testCampaign123456';
            insert c;
            List<Contact> lictcon= new list<Contact>();
            lictcon.add(c);
            Betsson_Contact_SVC.createTasksOn_VIP_ContactOwnwerChange(lictcon);
            //Betsson_Contact_SVC.createCustomerOffBoardingTasks(lictcon);
			
            
        }        
        Test.stopTest();
    }
    public static testmethod void testExitSETasks() {
        Test.startTest();
        
        User ccrm = Betsson_TEST_Utilities.getUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1',false,false,'test.testcl33ass@live.com');
        insert ccrm;
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla22ss@betssongroup.com');
        insert u1;
        System.runAs(ccrm){
        	KAM_Profile__c KAMCCRM  = Betsson_TEST_Utilities.createKAMProfile(ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
        }
        System.runAs(u1){
            Brand__c b = Betsson_TEST_Utilities.createBrand('NordicBetTest',null);           
            
            Country__c country = new Country__c(Name ='Malta'); 
            country.Country_Code__c='MT';
			insert country;
           
            Account a=new Account(Name = 'Test', RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
        	insert a;
            
            Contact c = new Contact(LastName = 'Test - WARNING',Is_VIP__c = true,Brand_Name__c = b.Id,Country__c = country.id,Is_Managed__c = true,KAM_Status__c = 'Warning',OwnerId = u1.Id,AccountId = a.Id,User_Account_Status__c = 'Active');
            c.RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
            c.Email = 'tasha.attard@betssongroup.com';
            c.customerGuid__c = 'testCampaign123456';
            insert c;
            List<Contact> lictcon= new list<Contact>();
            lictcon.add(c);
			Betsson_Contact_SVC.setDateFieldsOnContact(lictcon);
            Betsson_Contact_SVC.postUpdatedContactsChatterFeeds(lictcon);
            Betsson_Contact_SVC.postBirthdayContactsChatterFeeds(lictcon);
            
        }        
        Test.stopTest();
    }
}