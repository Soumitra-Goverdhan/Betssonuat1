@isTest
public with sharing class Test_Techsson_HealthCheck {
public static testmethod void TestContactBirthDayNotification(){ 
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla11ss@betssongroup.com');
        insert u1;
        User u2 = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard1','Tasha.Attard1@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla22ss@betssongroup.com');
        insert u2;
        List<Brand__c> brands=new List<Brand__c>();
        System.runAs(u1){ 
            
            brands.add(new Brand__c(Name ='NordicBetTest', Brand_ID_Platform__c = '23', Acronym__c = 'NBT'));
            brands.add(new Brand__c(Name ='BetsafeTest', Brand_ID_Platform__c = '23', Acronym__c = 'NBT'));  
            insert brands;
            
            Account a=new Account(Name = 'Test',Email__c='test@test.com', RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            insert a;
                    
            contact c1= Betsson_TEST_Utilities.getContact('Madeleine', 'Test Markne', brands[0], true, 'test@test.com', Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),a);
            c1.OwnerId=u1.Id;
            c1.Next_Anniversary__c=Date.today().addDays(3);
            c1.Next_Birthday__c=Date.today().addDays(3);
            insert c1;
            
            System.runAs(u2){
                Techsson_HealthCheck bca_batch=new Techsson_HealthCheck();
                Database.executeBatch(bca_batch);
            }
        }
        Test.stopTest();  
	}
}