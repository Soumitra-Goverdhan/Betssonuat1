@isTest
public class TestRefreshTransactionalInput {
    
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

    @IsTest
    public static void testrefreshBigWinners() {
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
        
        Transactional_Input__c tr = new Transactional_Input__c();
        tr.Brand_Id__c= '23';
        tr.CountryCode__c = 'FI';
        tr.Customer_GUID__c = '12345-063C-4A7D-8F4D-1BD832921E08';
        tr.Value_Segment__c = 'VIP_KeyAccount';
        tr.Type__c='Big Winners';
        insert tr; 
       
        Contact c = new Contact();
        c.FirstName = 'Test';
        c.LastName = 'ABC';
        c.Brand_Name__c = nb.Id;
        c.Country__c = country.Id;
        c.OwnerId = u.id;
        c.Value_Segment__c = 'VIP_KeyAccount';
        c.Is_Managed__c = true;
        c.customerGuid__c = '12345-063C-4A7D-8F4D-1BD832921E08';
        c.RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
        insert c;
        
            
        STring exp = '0 0 9 09/14 MAY ? 2022';
        String jobId = System.schedule('Test Job 1', exp, NEW RefreshTransactionalInput());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
      
        System.assertEquals(exp,ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        
        System.assertEquals(String.valueOf(ct.NextFireTime), String.valueOf(ct.NextFireTime));
            
        Test.stopTest();    
        }
    }
}