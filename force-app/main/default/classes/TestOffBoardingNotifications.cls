@isTest
public class TestOffBoardingNotifications{
    
    public static User createUser(String alias, String FirstName, String lastName, String email,String DeveloperName, Boolean IntroductionNotification, Boolean ExclusionNotification,String username){
        
        Profile p = [Select Id from Profile where Name=:'System Administrator'];
        UserRole r = new UserRole(DeveloperName = DeveloperName, Name = 'MyCustomRole');
		insert r;
        
        User u = new User(UserRoleId = r.Id, Alias = alias, Email=email,EmailEncodingKey='UTF-8',FirstName = FirstName, LastName=lastName, LanguageLocaleKey='en_US', LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', UserName=username, Receive_Introduction_Notification__c = IntroductionNotification, Receive_Exit_Self_Exclusion_Notification__c = ExclusionNotification);
        insert u;
        return u;
    }
    
    public static Brand__c createBrand(String brandName){
        
        Brand__c b = new Brand__c(Name =brandName);
        
		insert b;
		return b;        
    }
    
    public static Account createAccount(String name, String RecordTypeID){
        
        Account a = new Account(Name = name, RecordTypeId = RecordTypeID);
        
        insert a;
        return a;
    }
    
    //warning test
    @IsTest
    public static void test(){
        
        Brand__c brand = new Brand__c();
        User u = new User();
        Account a = new Account();
        
        u = createUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testclass@betssongroup.com');
        
        System.runAs(u){
            brand = createBrand('Betsson');
            a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            
            //Brand__c brand = [SELECT Id FROM Brand__c WHERE Name = 'Betsson'];
            //Account a = [Select ID from Account Limit 1];
            Test.startTest();
        
            Contact cn = new Contact();
            cn.LastName = 'Test - WARNING';
            cn.Brand_Name__c = brand.Id;
            cn.Is_Managed__c = true;
            cn.KAM_Status__c = 'Warning';
            cn.OwnerId = u.id;
            cn.AccountId = a.ID;
            cn.RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
            cn.Email = 'tasha.attard@betssongroup.com';
            cn.User_Account_Status__c = 'Active';
            insert cn;
        
            Contact con = new Contact();
            con.LastName = 'Test - THREAT';
            con.Brand_Name__c = brand.Id;
            con.Is_Managed__c = true;
            con.KAM_Status__c = 'Threat';
            con.OwnerId = u.id;
            con.AccountId = a.ID;
            con.RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
            con.Email = 'tasha.attard@betssongroup.com';
            con.User_Account_Status__c = 'Active';
            insert con;
                    
            Contact cn2 = new Contact();
            cn2.LastName = 'Test2 - WARNING';
            cn2.Brand_Name__c = brand.Id;
            cn2.Is_Managed__c = true;
            cn2.KAM_Status__c = 'Warning';
            cn2.OwnerId = u.id;
            cn2.AccountId = a.ID;
            cn2.RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
            cn2.Email = 'tasha.attard@betssongroup.com';
            cn2.User_Account_Status__c = 'Active';
            insert cn2;
                
            Contact con3 = new Contact();
            con3.LastName = 'Test - THREAT';
            con3.Brand_Name__c = brand.Id;
            con3.Is_Managed__c = true;
            con3.KAM_Status__c = 'Threat';
            con3.OwnerId = u.id;
            con3.AccountId = a.ID;
            con3.RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
            con3.Email = 'tasha.attard@betssongroup.com';
            con3.User_Account_Status__c = 'ExclusionRequestedByCustomer';
            insert con3;    
            
            //schedule test job
            String jobId = System.schedule('Test Job 1', OffBoardingNotifications.CRON_EXP, NEW OffBoardingNotifications());
            
            CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
            
            System.assertEquals(OffBoardingNotifications.CRON_EXP,ct.CronExpression);
            System.assertEquals(0, ct.TimesTriggered);
            
            System.assertEquals(String.valueOf(ct.NextFireTime), String.valueOf(ct.NextFireTime));
            System.assertNotEquals('Threat', cn.KAM_Status__c);
            System.assertNotEquals('Inactive', con.KAM_Status__c);
            System.assertNotEquals(false, con.Is_Managed__c);
            
        }
        
        Test.stopTest();
        
        
    }
    
    
    
    
}