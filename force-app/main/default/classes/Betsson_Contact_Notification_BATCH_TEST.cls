/* 
About
------
Description: test class that covers the scenarios in Betsson_Contact_Notification_BATCH
Created Date: Jun 2023

History
-------
Created : Jun 2023 Jyothirmai M

*/
@isTest
public with sharing class Betsson_Contact_Notification_BATCH_TEST {
    
    @isTest
    static void TestContactBirthDayNotification(){ 
        Test.startTest();
        
        String uniq = String.valueOf(DateTime.now().getTime());
        
        User u1 = Betsson_TEST_Utilities.getUser('TA','Tasha','Attard','t1@test.com','MyCustomRole2',true,true,'t1+'+uniq+'@test.com');
        insert u1;
        
        User u2 = Betsson_TEST_Utilities.getUser('TA','asha','Attard1','asha@test.com','MyCustomRole2',true,true,'asha+'+uniq+'@test.com');
        insert u2;
        
        User u3 = Betsson_TEST_Utilities.getUser('TA','No','Notif','n@test.com','MyCustomRole2',false,false,'n+'+uniq+'@test.com');
        insert u3;
        
        List<Brand__c> brands = new List<Brand__c>();
        
        System.runAs(u1){ 
            brands.add(new Brand__c(Name ='NordicBetTest', Brand_ID_Platform__c = '23', Acronym__c = 'NBT', Brand_Group__c = 'Techsson'));            
            insert brands;
            
            Account a = new Account(Name = 'Test', Email__c='test@test.com',
                                    RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            insert a;
            
            Contact c1 = Betsson_TEST_Utilities.getContact('Madeleine','Valid', brands[0], true, 'test@test.com',
                                                           Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(), a);
            c1.OwnerId = u1.Id;
            c1.User_Account_Status__c = 'Active';
            c1.Accept_Personal_Contact__c = 'Yes';
            c1.Next_Anniversary__c = Date.today().addDays(1);
            c1.Next_Birthday__c = Date.today();
            insert c1;
            
            Contact c2 = c1.clone(false,true,false,false);
            c2.LastName = 'NoContact';
            c2.Accept_Personal_Contact__c = 'No';
            insert c2;
            
            Contact c3 = c1.clone(false,true,false,false);
            c3.LastName = 'NoNotif';
            c3.OwnerId = u3.Id;
            insert c3;
            
            insert new Task(
                WhoId = c1.Id,
                ActivityDate = c1.Next_Birthday__c,
                Category__c = 'Birthday',
                Status = 'Open',
                RecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('VIP_Standard_Tasks').getRecordTypeId()
            );
            
            System.runAs(u2){
                Database.executeBatch(new Betsson_Contact_Notification_BATCH('BIRTHDAY_NOTIFICATION',5),5);
            }
        }
        
        Test.stopTest();
    }
    
    @isTest
    static void TestContactAnniversaryNotification(){ 
        Test.startTest();
        
        String uniq = String.valueOf(DateTime.now().getTime());
        
        User u1 = Betsson_TEST_Utilities.getUser('TA','Tasha','Attard','t4@test.com','MyCustomRole2',true,true,'t4+'+uniq+'@test.com');
        insert u1;
        
        User u2 = Betsson_TEST_Utilities.getUser('TA','Tasha','Attard1','t5@test.com','MyCustomRole2',true,true,'t5+'+uniq+'@test.com');
        insert u2;
        
        List<Brand__c> brands = new List<Brand__c>();
        
        System.runAs(u1){ 
            brands.add(new Brand__c(Name ='NordicBetTest', Brand_ID_Platform__c = '23', Acronym__c = 'NBT', Brand_Group__c = 'Techsson'));
            insert brands;
            
            Account a = new Account(Name = 'Test', Email__c='test@test.com',
                                    RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            insert a;
            
            Contact c1 = Betsson_TEST_Utilities.getContact('Madeleine','Anniv', brands[0], true, 'test@test.com',
                                                           Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(), a);
            c1.OwnerId = u1.Id;
            c1.User_Account_Status__c = 'Active';
            c1.Accept_Personal_Contact__c = 'Yes';
            c1.Next_Anniversary__c = Date.today();
            c1.Next_Birthday__c = Date.today().addDays(1);
            insert c1;
            
            insert new Task(
                WhoId = c1.Id,
                ActivityDate = c1.Next_Anniversary__c,
                Category__c = 'Anniversary',
                Status = 'Open',
                RecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('VIP_Standard_Tasks').getRecordTypeId()
            );
            
            System.runAs(u2){
                Database.executeBatch(new Betsson_Contact_Notification_BATCH('ANNIVERSARY_NOTIFICATION',5),5);
            }
        }
        
        Test.stopTest();
    }
}