@isTest
public with sharing class InboundEmail_ContactTask_SVC_TEST {

    private static User createUser(String a,String e,String u){
        Profile p=[SELECT Id FROM Profile WHERE Name='System Administrator' LIMIT 1];
        UserRole r=new UserRole(DeveloperName=a+'Role',Name=a+'Role');insert r;
        User usr=new User(Alias=a,Email=e,EmailEncodingKey='UTF-8',LastName=a,LanguageLocaleKey='en_US',LocaleSidKey='en_US',ProfileId=p.Id,TimeZoneSidKey='America/Los_Angeles',UserName=u,UserRoleId=r.Id);
        insert usr;return usr;
    }

    private static KAM_Profile__c createKAM(User u){
        KAM_Profile__c k=new KAM_Profile__c(KAM__c=u.Id,Active__c=true);
        insert k;return k;
    }

    private static Contact createContact(String email,User owner,Id kamId){
        Account a=new Account(Name='TestAcc');insert a;
        Contact c=new Contact(LastName='Test',Email=email,AccountId=a.Id,OwnerId=owner.Id,KAM_Profile__c=kamId);
        insert c;return c;
    }

    @isTest
    static void testFullInboundFlow(){

        // Create setup objects FIRST
        User ccrm=createUser('ccrm','ccrm@test.com','ccrm1@test.com');
        User kam=createUser('kam','kam@test.com','kam1@test.com');

        System.runAs(ccrm){

            // Non-setup objects inside runAs
            KAM_Profile__c ccrmKAM=createKAM(ccrm);
            Central_CRM__c setting=new Central_CRM__c(SetupOwnerId=UserInfo.getOrganizationId(),UserID__c=ccrm.Id,KAMProfileID__c=ccrmKAM.Id);
            insert setting;

            KAM_Profile__c kamKAM=createKAM(kam);
            Contact con=createContact('contact@test.com',kam,kamKAM.Id);

            Messaging.InboundEmail email=new Messaging.InboundEmail();
            Messaging.InboundEnvelope env=new Messaging.InboundEnvelope();

            email.subject='Test Email';
            email.fromAddress='sender@test.com';
            email.toAddresses=new List<String>{'contact@test.com','unknown@test.com'};
            email.htmlBody='<html><body>TestEmail KAM-022'+kamKAM.Name+'</body></html>';
            email.plainTextBody='Body '+kamKAM.Name;

            Messaging.InboundEmail.BinaryAttachment b=new Messaging.InboundEmail.BinaryAttachment();
            b.body=Blob.valueOf('bin');b.fileName='file1.txt';b.mimeTypeSubType='text/plain';
            email.binaryAttachments=new Messaging.InboundEmail.BinaryAttachment[]{b};

            Messaging.InboundEmail.TextAttachment t=new Messaging.InboundEmail.TextAttachment();
            t.body='txt';t.fileName='file2.txt';t.mimeTypeSubType='text/plain';
            email.textAttachments=new Messaging.InboundEmail.TextAttachment[]{t};

            Test.startTest();
            new InboundEmail_ContactTask_SVC().handleInboundEmail(email,env);
            Test.stopTest();

            System.assertEquals(2,[SELECT Count() FROM Task]);
            System.assert([SELECT Count() FROM Attachment]>0);
        }
    }

    @isTest
    static void testCCRMOverride(){

        User ccrm=createUser('ccrm2','ccrm2@test.com','ccrm2@test.com');

        System.runAs(ccrm){

            KAM_Profile__c ccrmKAM=createKAM(ccrm);
            Central_CRM__c setting=new Central_CRM__c(SetupOwnerId=UserInfo.getOrganizationId(),UserID__c=ccrm.Id,KAMProfileID__c=ccrmKAM.Id);
            insert setting;

            Contact c=createContact('override@test.com',ccrm,ccrmKAM.Id);

            Messaging.InboundEmail email=new Messaging.InboundEmail();
            Messaging.InboundEnvelope env=new Messaging.InboundEnvelope();

            email.subject='Owner Test';
            email.fromAddress='sender@test.com';
            email.toAddresses=new List<String>{'override@test.com'};
            email.htmlBody='<html></html>';
            email.plainTextBody='Test';

            Test.startTest();
            new InboundEmail_ContactTask_SVC().handleInboundEmail(email,env);
            Test.stopTest();

            Task t=[SELECT OwnerId FROM Task LIMIT 1];
            System.assertEquals(ccrm.Id,t.OwnerId);
        }
    }
    @isTest
    static void testlogErrors(){
        
            Test.startTest();
            new InboundEmail_ContactTask_SVC().logError('point','message','body');
            Test.stopTest();
        }
    
}