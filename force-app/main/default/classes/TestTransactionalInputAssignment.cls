@isTest
private class TestTransactionalInputAssignment {
    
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
    
    public static Country__c createCountry(String countryName){
        
        Country__c c = new Country__c(Name =countryName);
        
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
            nb = createBrand('NordicBet');
            country = createCountry('Belarus');
        
            //Brand__c nb = [SELECT Id FROM Brand__c WHERE Name = 'NordicBet'];
            
            //Country__c country = [SELECT Id FROM Country__c WHERE Name='Belarus'];
    
            // profile 1
            KAM_Profile__c kp = new KAM_Profile__c ();
            kp.KAM__c = u.id;
            kp.Start_Date__c = Date.today();
            kp.Manage_VIP_Customers__c = true;
            kp.Manage_VIP_Key_Account_Customers__c = true;
            kp.Manage_VIP_Diamonds_Customers__c = true;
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
            
                   
            // profile 2
            KAM_Profile__c kp2 = new KAM_Profile__c ();
            kp2.KAM__c = u.id;
            kp2.Start_Date__c = Date.today();
            kp2.Manage_VIP_Customers__c = true;
            kp2.Manage_VIP_Key_Account_Customers__c = true;
            kp2.Manage_VIP_Diamonds_Customers__c = true;
            kp2.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
            insert kp2;
            
            KAM_Profile_Brand__c kpb2 = new KAM_Profile_Brand__c();
            kpb2.Brand__c = nb.Id;
            kpb2.KAM_Profile__c = kp2.Id;
            insert kpb2; 
                    
            KAM_Profile_Country__c kpc2 = new KAM_Profile_Country__c();
            kpc2.Country__c = country.Id;
            kpc2.KAM_Profile__c = kp2.Id;
            insert kpc2;
           
            Profile_Exclusion_Rules__c pexr = new Profile_Exclusion_Rules__c();
            pexr.Active__c = true;
            pexr.Brand__c = nb.Id;
            pexr.Country__c	= country.Id;
            pexr.Exclude_VIP_Customers__c = false;
            pexr.Exclude_VIP_Diamond_Customers__c = true;	
            pexr.Exclude_VIP_Key_Account_Customers__c = false;
            insert pexr;	
           
            KAM_Profile_Profile_Exclusion_Rules__c pex = new KAM_Profile_Profile_Exclusion_Rules__c();
            pex.KAM_Profile__c = kp2.Id;
            pex.Profile_Exclusion_Rules__c = pexr.Id;
            insert pex;
           
            Contact c= new Contact();
            c.FirstName = 'Test';
            c.LastName = 'ABC';
            c.Brand_Name__c = nb.Id;
            c.Country__c = country.Id;
            c.OwnerId = u.id;
            c.KAM_Profile__c =kp.Id;
            c.Value_Segment__c = 'VIP';
            c.Is_Managed__c = true;
            c.customerGuid__c = 'daa7c818-bdd9-4egd-82ab-75108c63cfd9';
            c.RecordTypeId= Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
            insert c;
            
            Contact c2= new Contact();
            c2.FirstName = 'Test';
            c2.LastName = 'ABC';
            c2.Brand_Name__c = nb.Id;
            c2.Country__c = country.Id;
            c2.OwnerId = u.id;
            c2.KAM_Profile__c =kp.Id;
            c2.Value_Segment__c = 'VIP_KeyAccount';
            c2.Is_Managed__c = true;
            c2.customerGuid__c = '123456c818-bdd9-4egd-82ab-75108c63cfd9';
            c2.RecordTypeId= Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
            insert c2;
            
            Contact c3= new Contact();
            c3.FirstName = 'Test';
            c3.LastName = 'ABC';
            c3.Brand_Name__c = nb.Id;
            c3.Country__c = country.Id;
            c3.OwnerId = u.id;
            c3.KAM_Profile__c =kp.Id;
            c3.Value_Segment__c = 'VIP_Diamond';
            c3.Is_Managed__c = true;
            c3.customerGuid__c = '123456c818-bdd9-4egd-82ab-75108c61234';
            c3.RecordTypeId= Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
            insert c3;
            
            Transactional_Input__c tr = new Transactional_Input__c();
            tr.Brand_Id__c= '23';
            tr.CountryCode__c = 'BY';
            tr.Customer_GUID__c = 'daa7c818-bdd9-4egd-82ab-75108c63cfd9';
            tr.Value_Segment__c = 'VIP';
            insert tr; 
            
            Transactional_Input__c tr2 = new Transactional_Input__c();
            tr2.Brand_Id__c= '23';
            tr2.CountryCode__c = 'BY';
            tr2.Customer_GUID__c = '123456c818-bdd9-4egd-82ab-75108c63cfd9';
            tr2.Value_Segment__c = 'VIP_KeyAccount';
            insert tr2; 
            
            Transactional_Input__c tr3 = new Transactional_Input__c();
            tr3.Brand_Id__c= '23';
            tr3.CountryCode__c = 'BY';
            tr3.Customer_GUID__c = '123456c818-bdd9-4egd-82ab-75108c61234';
            tr3.Value_Segment__c = 'VIP_Diamond';
            insert tr3; 
            
           
            
            TransactionalInputAssignment.TransactionalInputAssignment(New ID[]{tr.Id});
            TransactionalInputAssignment.TransactionalInputAssignment(New ID[]{tr2.Id});
            TransactionalInputAssignment.TransactionalInputAssignment(New ID[]{tr3.Id});
            
            Test.stopTest();         
        }
    }
    
    @isTest
    public static void testContactNotFound(){
        Test.startTest();
        
        Transactional_Input__c tr = new Transactional_Input__c();
        tr.Brand_Id__c= '28';
        tr.CountryCode__c = 'BY';
        tr.Customer_GUID__c = '6778EB14-003C-E311-8BFF-F6E506A9D39D';
        tr.Value_Segment__c = 'VIP_KeyAccount';
        insert tr; 
        
        Transactional_Input__c tr2 = new Transactional_Input__c();
        tr2.Brand_Id__c= '28';
        tr2.CountryCode__c = 'BY';
        tr2.Customer_GUID__c = '6778EB14-003C-E311-8BFF-F6E506A9D39D';
        tr2.Value_Segment__c = 'VIP';
        insert tr2; 
        
        
        Transactional_Input__c tr3 = new Transactional_Input__c();
        tr3.Brand_Id__c= '28';
        tr3.CountryCode__c = 'BY';
        tr3.Customer_GUID__c = '6778EB14-003C-E311-8BFF-F6E506A9D39D';
        tr3.Value_Segment__c = 'VIP_Diamond';
        insert tr3; 
        
        
        Transactional_Input__c tr4 = new Transactional_Input__c();
        tr4.Brand_Id__c= '23';
        tr4.CountryCode__c = 'NO';
        tr4.Customer_GUID__c = '6778EB14-003C-E311-8BFF-F6E506A9D39D';
        tr4.Value_Segment__c = 'VIP_KeyAccount';
        insert tr4; 
        
        Transactional_Input__c tr5= new Transactional_Input__c();
        tr5.Brand_Id__c= '23';
        tr5.CountryCode__c = 'NO';
        tr5.Customer_GUID__c = '6778EB14-003C-E311-8BFF-F6E506A9D39D';
        tr5.Value_Segment__c = 'VIP';
        insert tr5; 
        
        
        Transactional_Input__c tr6 = new Transactional_Input__c();
        tr6.Brand_Id__c= '23';
        tr6.CountryCode__c = 'NO';
        tr6.Customer_GUID__c = '6778EB14-003C-E311-8BFF-F6E506A9D39D';
        tr6.Value_Segment__c = 'VIP_Diamond';
        insert tr6; 
        
        
        TransactionalInputAssignment.TransactionalInputAssignment(New ID[]{tr.Id});
        TransactionalInputAssignment.TransactionalInputAssignment(New ID[]{tr2.Id});
        TransactionalInputAssignment.TransactionalInputAssignment(New ID[]{tr3.Id});
        TransactionalInputAssignment.TransactionalInputAssignment(New ID[]{tr4.Id});
        TransactionalInputAssignment.TransactionalInputAssignment(New ID[]{tr5.Id});
        TransactionalInputAssignment.TransactionalInputAssignment(New ID[]{tr6.Id});
        Test.stopTest(); 

        

    }
    
   
}