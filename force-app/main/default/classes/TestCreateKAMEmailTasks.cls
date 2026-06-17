@isTest

public class TestCreateKAMEmailTasks{
    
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
    
    public static Country__c createCountry(String countryName){
        
        Country__c c = new Country__c(Name =countryName);
        
		insert c;
		return c;        
    }
    
    public static Account createAccount(String name, String RecordTypeID){
        
        Account a = new Account(Name = name, RecordTypeId = RecordTypeID);
        
        insert a;
        return a;
    }
    
    
    public static Brand__c createBrand(String brandName){
        
        Brand__c b = new Brand__c(Name =brandName);
        
		insert b;
		return b;        
    }
    
    public static Brand_Email__c createBrandEmail(String domainName, String brandEmailID, Brand__c b){
        
        Brand_Email__c be = new Brand_Email__c(Brand__c = b.ID, Name = brandEmailID, Email_Domain__c = domainName);
        insert be;
        
        return be;
        
    }
    
    public static Contact createContact(String lastName, String RecordTypeID, Country__c country, Brand__c brand, String valueSegment, Account a, String emailaddr){
        
        Contact c = new Contact(LastName = lastName, Country__c = country.ID, Brand_Name__c = brand.ID, Value_Segment__c = valueSegment, RecordTypeId = RecordTypeID, AccountId = a.ID, Accept_Personal_Contact__c = 'No', Email = emailaddr);
        
        insert c;
        return c;
    }
    
    //Test: Contact exists for brand
    public static testMethod void TestInBoundEmail(){
        
        
        KAM_Profile__c KAMCCRM = new KAM_Profile__C();
        
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','test.testclass@live.com');
        
        System.runAs(ccrm){
        
            Country__c countryMalta = createCountry('Malta');
            Brand__c brandRacebets = createBrand('Racebets');
            Brand_Email__c emailRacebets = createBrandEmail('racebets.com', 'Racebets Domain', brandRaceBets);
            
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'VIP',a, 'dylan.agius@betssongroup.com');
    
            Messaging.InboundEmail email = new Messaging.InboundEmail();
            Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
                
            email.subject = 'Test';
            email.plainTextBody = 'This is a test email';
            email.toAddresses= new List<String>();
            email.toAddresses.Add('dylan.agius@betssongroup.com');
            email.fromAddress = 'loyalty@racebets.com';
            email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph.</p></body></html>';
            
            System.assert(email.toAddresses !=null);
            System.assert(email.binaryAttachments == null);
            System.assert(email.textAttachments == null);
            
            
            //CreateEmailTasks emailtasks = new CreateEmailTasks();
            System.assert(email != null);
            System.assert(env != null);
            
            CreateKAMEmailTasks.handleInboundEmail(email,env);
            //emailtasks.handleInboundEmail(email,env);
        }
    
    }
    
    // Test: Contact does not exist
    public static testMethod void TestInBoundEmail2(){
        
        KAM_Profile__c KAMCCRM = new KAM_Profile__C();
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','test.testclass@live.com');
        
        System.runAs(ccrm){
        	KAMCCRM  = createKAMProfile(ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            Country__c countryMalta = createCountry('Malta');
            Brand__c brandRacebets = createBrand('Racebets');
            Brand_Email__c emailRacebets = createBrandEmail('racebets.com', 'Racebets Domain', brandRaceBets);
            
            
                
            email.subject = 'Test';
            email.plainTextBody = 'This is a test email';
            email.toAddresses= new List<String>();
            email.toAddresses.Add('dylan.agius@betssongroup.com');
            email.fromAddress = 'loyalty@racebets.com';
            email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph.</p></body></html>';
            
            System.assert(email.toAddresses !=null);
            System.assert(email.binaryAttachments == null);
            System.assert(email.textAttachments == null);
            
            
            //CreateEmailTasks emailtasks = new CreateEmailTasks();
            System.assert(email != null);
            System.assert(env != null);
            
            CreateKAMEmailTasks.handleInboundEmail(email,env);
        }
        
        
    }
    
    //Test: multiple to addresses, both contacts exist 
     static testMethod void TestInBoundEmail3(){
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
         
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','test.testclass@live.com');
        
        System.runAs(ccrm){
       
            email.subject = 'Test';
            email.plainTextBody = 'This is a test email';
            email.toAddresses= new List<String>();
            email.toAddresses.Add('tasha.attard@betssongroup.com');
            email.toAddresses.Add('b.group@example.com');
            email.fromAddress = 'loyalty@betsson.com';
            email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph.</p></body></html>';
            
            System.assert(email.toAddresses.size() == 2);
            System.assert(email.toAddresses !=null);
            System.assert(email.binaryAttachments == null);
            System.assert(email.textAttachments == null);
            
            //CreateEmailTasks emailtasks = new CreateEmailTasks();
            System.assert(email != null);
            System.assert(env != null);
            
            CreateKAMEmailTasks.handleInboundEmail(email,env);
        }
    }
    
    //Test: Binary Attachment (Contact exists)
     static testMethod void TestInBoundEmail4(){
         
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
       	Messaging.InboundEmail.BinaryAttachment a = new Messaging.InboundEmail.BinaryAttachment();
         
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','test.testclass@live.com');
        
        System.runAs(ccrm){
       
            email.subject = 'Test';
            email.plainTextBody = 'This is a test email';
            email.toAddresses= new List<String>();
            email.toAddresses.Add('tasha.attard@betssongroup.com');
            email.fromAddress = 'loyalty@betsson.com';
            email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph.</p><img src="cid:myattach@fdsfds" alt="Mountain View" style="width:304px;height:228px;"></body></html>';
            
            a.body = blob.valueOf('test');
            a.fileName = 'myattach';
            a.mimeTypeSubType = 'plain/txt';
            
            email.binaryAttachments = new Messaging.inboundEmail.BinaryAttachment[] {a};
                           
            //CreateEmailTasks emailtasks = new CreateEmailTasks();
            System.assert(email != null);
            System.assert(env != null);
            
            CreateKAMEmailTasks.handleInboundEmail(email,env);
        }
    }
    
    //Test: Test Attachment (Contact exists)
    static testMethod void TestInBoundEmail5(){
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
       	Messaging.InboundEmail.TextAttachment a = new Messaging.InboundEmail.TextAttachment();
        
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','test.testclass@live.com');
        
        System.runAs(ccrm){
       
            email.subject = 'Test';
            email.plainTextBody = 'This is a test email';
            email.toAddresses= new List<String>();
            email.toAddresses.Add('tasha.attard@betssongroup.com');
            email.fromAddress = 'loyalty@betsson.com';
            email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph.</p></body></html>';
            
            a.body = 'test';
            a.fileName = 'my attachment';
            a.mimeTypeSubType = 'plain/txt';
            
            email.textAttachments= new Messaging.inboundEmail.TextAttachment[] {a};
                            
            //CreateEmailTasks emailtasks = new CreateEmailTasks();
            System.assert(email != null);
            System.assert(env != null);
            
            CreateKAMEmailTasks.handleInboundEmail(email,env);
        }
    }
    
    //Test: Contact exists for brand
    static testMethod void TestInBoundEmail6(){
        
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','test.testclass@live.com');
        
        System.runAs(ccrm){
            
            Account a = new Account(); 
            a.Name = 'Tasha Attard';
            a.RecordTypeId='0122400000111AaAAI';
            insert a; 
            
            Brand__c b = createBrand('Betsson');
            Country__c country = createCountry('Malta');
            
            Contact c= new Contact();
            c.FirstName = 'Tasha';
            c.LastName = 'Attard';
            c.Brand_Name__c = b.id;
            c.Country__c = country.ID;
            c.OwnerId = '00524000007TYghAAG';
            c.AccountId = a.Id;
            c.Email = 'tasha.attard@betssongroup.com';
            insert c;
                  
            email.subject = 'Test  Contact';
            email.plainTextBody = 'This is a test email';
            email.toAddresses= new List<String>();
            email.toAddresses.Add('tasha.attard@betssongroup.com');
            email.fromAddress = 'loyalty-a@betsson.com';
            email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph.</p></body></html>';
            
            System.assert(email.toAddresses !=null);
            System.assert(email.binaryAttachments == null);
            System.assert(email.textAttachments == null);
                    
            //CreateEmailTasks emailtasks = new CreateEmailTasks();
            System.assert(email != null);
            System.assert(env != null);
            
            CreateKAMEmailTasks.handleInboundEmail(email,env);
        }
    
    }
    
    @isTest
    public static void testContactExistingNotCCRMKAMText(){
        
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile__c KAMCCRM = new KAM_Profile__c();
        Brand_Email__c emailRacebets = new Brand_Email__c();
        
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','test.testclass@live.com');
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        
        System.runAs(ccrm){
        	KAMCCRM  = createKAMProfile(ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            countryMalta = createCountry('Malta');
            brandRaceBets = createBrand('RaceBets');
            emailRacebets = createBrandEmail('racebets.com', 'Racebets Domain', brandRaceBets);
        }
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'VIP',a,'dylan.agius@betssongroup.com');
            
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            c.KAM_Profile__c = KAMDylan.ID;
            update c;
            
            Messaging.InboundEmail email = new Messaging.InboundEmail();
            Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
            
            KAMDylan = [SELECT Name FROM KAM_Profile__C Where ID=: KAMDylan.ID];
            
            email.subject = 'Test  Contact';
            email.plainTextBody = 'This is a test email'+KAMDylan.Name;
            email.toAddresses= new List<String>();
            email.toAddresses.Add('dylan.agius@betssongroup.com');
            email.fromAddress = 'loyalty-a@racebets.com';
            email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph.</p></body></html>';
            
            List<Task> tasksOld = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
            System.debug(tasksOld.size());
            System.assertEquals(0, tasksOld.size());

            CreateKAMEmailTasks.handleInboundEmail(email,env);
            
            List<Task> tasksNew = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
			System.debug(tasksNew.size());  
            System.assertEquals(1, tasksNew.size());

        }
        
    }
    
    @isTest
    public static void testContactExistingNotCCRMKAM(){
        
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile__c KAMCCRM = new KAM_Profile__c();
        Brand_Email__c emailRacebets = new Brand_Email__c();
        
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','test.testclass@live.com');
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        
        System.runAs(ccrm){
        	KAMCCRM  = createKAMProfile(ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            countryMalta = createCountry('Malta');
            brandRaceBets = createBrand('RaceBets');
            emailRacebets = createBrandEmail('racebets.com', 'Racebets Domain', brandRaceBets);
        }
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'VIP',a,'dylan.agius@betssongroup.com');
            
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            c.KAM_Profile__c = KAMDylan.ID;
            update c;
            
            Messaging.InboundEmail email = new Messaging.InboundEmail();
            Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
            
            KAMDylan = [SELECT Name FROM KAM_Profile__C Where ID=: KAMDylan.ID];
            
            email.subject = 'Test  Contact';
            email.plainTextBody = 'This is a test email';
            email.toAddresses= new List<String>();
            email.toAddresses.Add('dylan.agius@betssongroup.com');
            email.fromAddress = 'loyalty-a@racebets.com';
            email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph. '+KAMDylan.Name+'</p></body></html>';
            
            List<Task> tasksOld = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
            System.debug(tasksOld.size());
            System.assertEquals(0, tasksOld.size());

            CreateKAMEmailTasks.handleInboundEmail(email,env);
            
            List<Task> tasksNew = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
			System.debug(tasksNew.size());  
            System.assertEquals(1, tasksNew.size());

        }
        
    }
    
    @isTest
    public static void testTwoContactsExisting(){
        
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile__c KAMCCRM = new KAM_Profile__c();
        Brand_Email__c emailRacebets = new Brand_Email__c();
        
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','test.testclass@live.com');
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        
        System.runAs(ccrm){
        	KAMCCRM  = createKAMProfile(ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            countryMalta = createCountry('Malta');
            brandRaceBets = createBrand('RaceBets');
            emailRacebets = createBrandEmail('racebets.com', 'Racebets Domain', brandRaceBets);
        }
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'VIP',a,'dylan.agius.test@betssongroup.com');
            Contact c2 = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'VIP',a,'dylan.agius.test@betssongroup.com');
            
            KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            
            KAMCCRM = [SELECT ID FROM KAM_Profile__c WHERE KAM__C =:ccrm.ID];
            
            c2.KAM_Profile__c = KAMCCRM.ID;
            c2.OwnerId = ccrm.ID;
            update c2;

            c.KAM_Profile__c = KAMDylan.ID;
            c.OwnerId = dylanUser.ID;
            update c;
            
            Messaging.InboundEmail email = new Messaging.InboundEmail();
            Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
            
            KAMDylan = [SELECT Name FROM KAM_Profile__C Where ID=: KAMDylan.ID];
            
            email.subject = 'Test  Contact';
            email.plainTextBody = 'This is a test email';
            email.toAddresses= new List<String>();
            email.toAddresses.Add('dylan.agius.test@betssongroup.com');
            email.fromAddress = 'loyalty-a@racebets.com';
            email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph. '+KAMDylan.Name+'</p></body></html>';
            
            List<Task> tasksOld = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
            System.debug(tasksOld.size());
            System.assertEquals(0, tasksOld.size());

            CreateKAMEmailTasks.handleInboundEmail(email,env);
            
            List<Task> tasksNew = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
			System.debug(tasksNew.size());  
            System.assertEquals(1, tasksNew.size());

        }
        
    }
    
    @isTest
    public static void testContactExistingCCRMKAM(){
        
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile__c KAMCCRM = new KAM_Profile__c();
        Brand_Email__c emailRacebets = new Brand_Email__c();
        
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','test.testclass@live.com');
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        
        System.runAs(ccrm){
        	KAMCCRM  = createKAMProfile(ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            countryMalta = createCountry('Malta');
            brandRaceBets = createBrand('RaceBets');
            emailRacebets = createBrandEmail('racebets.com', 'Racebets Domain', brandRaceBets);
        }
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'VIP',a,'dylan.agius.test@betssongroup.com');
            
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            KAMCCRM = [SELECT ID FROM KAM_Profile__c WHERE KAM__C =:ccrm.ID];
            c.KAM_Profile__c = KAMCCRM.ID;
            update c;
            System.debug('KAMCCRM ID: '+KAMCCRM.ID);
            System.debug(c);
            
            Messaging.InboundEmail email = new Messaging.InboundEmail();
            Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
            
            KAMDylan = [SELECT Name FROM KAM_Profile__C Where ID=: KAMDylan.ID];
            
            email.subject = 'Test  Contact';
            email.plainTextBody = 'This is a test email';
            email.toAddresses= new List<String>();
            email.toAddresses.Add('dylan.agius.test@betssongroup.com');
            email.fromAddress = 'loyalty-a@racebets.com';
            email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph. '+KAMDylan.Name+'</p></body></html>';
            
            List<Task> tasksOld = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
            System.debug(tasksOld.size());
            System.assertEquals(0, tasksOld.size());

            CreateKAMEmailTasks.handleInboundEmail(email,env);
            
            List<Task> tasksNew = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
			System.debug(tasksNew.size());  
            System.assertEquals(1, tasksNew.size());

        }
        
    }
    
    @isTest
    public static void testOneKAMHTML(){
        
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        Brand_Email__c emailRacebets = new Brand_Email__c();
        
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','test.testclass@live.com');
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            countryMalta = createCountry('Malta');
            brandRaceBets = createBrand('RaceBets');
            emailRacebets = createBrandEmail('racebets.com', 'Racebets Domain', brandRaceBets);
            
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            
            Messaging.InboundEmail email = new Messaging.InboundEmail();
            Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
            
            KAMDylan = [SELECT Name FROM KAM_Profile__C Where ID=: KAMDylan.ID];
            
            email.subject = 'Test  Contact';
            email.plainTextBody = 'This is a test email';
            email.toAddresses= new List<String>();
            email.toAddresses.Add('tasha.attard@betssongroup.com');
            email.fromAddress = 'loyalty-a@betsson.com';
            email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph. '+KAMDylan.Name+'</p></body></html>';
            
            List<Task> tasksOld = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
            System.debug(tasksOld.size());
            System.assertEquals(0, tasksOld.size());

            CreateKAMEmailTasks.handleInboundEmail(email,env);
            
            List<Task> tasksNew = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
			System.debug(tasksNew.size());  
            System.assertEquals(1, tasksNew.size());

        }  
    }
    
    @isTest
    public static void testTwoKAMsHTML(){
        
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile__c KAMTasha = new KAM_profile__c();
        
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','test.testclass@live.com');
        
        User tashaUser = createUser('Tash', 'Tasha','Attard','tasha.attard@betssongroup.com','MyCustomRole2','tasha.attard.testclass@betssongroup.com');
        System.runAs(tashaUser){
            
        	KAMTasha  = createKAMProfile(tashaUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            KAMTasha = [SELECT Name FROM KAM_Profile__C Where ID=: KAMTasha.ID];
        }
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole3','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            
            Messaging.InboundEmail email = new Messaging.InboundEmail();
            Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
            
            KAMDylan = [SELECT Name FROM KAM_Profile__C Where ID=: KAMDylan.ID];
            
            email.subject = 'Test  Contact';
            email.plainTextBody = 'This is a test email';
            email.toAddresses= new List<String>();
            email.toAddresses.Add('tasha.attard@betssongroup.com');
            email.fromAddress = 'loyalty-a@betsson.com';
            email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph. '+KAMDylan.Name+''+KAMTasha.Name+'</p></body></html>';
            
            List<Task> tasksOld = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
            System.assertEquals(0, tasksOld.size());

            CreateKAMEmailTasks.handleInboundEmail(email,env);
            
            List<Task> tasksNew = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
            System.assertEquals(1, tasksNew.size());
            
            tasksNew = [SELECT ID FROM Task WHERE OwnerId =: tashaUser.ID];
            System.assertEquals(0, tasksNew.size());

        }  
    }
    
    @isTest
    public static void testOneKAMText(){
        
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','test.testclass@live.com');
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            
            Messaging.InboundEmail email = new Messaging.InboundEmail();
            Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
            
            KAMDylan = [SELECT Name FROM KAM_Profile__C Where ID=: KAMDylan.ID];
            
            email.subject = 'Test  Contact';
            email.plainTextBody = 'This is a test email'+KAMDylan.Name;
            email.toAddresses= new List<String>();
            email.toAddresses.Add('tasha.attard@betssongroup.com');
            email.fromAddress = 'loyalty-a@betsson.com';
            email.htmlBody = '<!DOCTYPE html><html></html>';
            
            List<Task> tasksOld = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
            System.debug(tasksOld.size());
            System.assertEquals(0, tasksOld.size());

            CreateKAMEmailTasks.handleInboundEmail(email,env);
            
            List<Task> tasksNew = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
			System.debug(tasksNew.size());  
            System.assertEquals(1, tasksNew.size());

        }  
    }
    
    @isTest
    public static void testTwoKAMsText(){
        
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile__c KAMTasha = new KAM_profile__c();

        
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','test.testclass@live.com');
        
        User tashaUser = createUser('Tash', 'Tasha','Attard','tasha.attard@betssongroup.com','MyCustomRole2','tasha.attard.testclass@betssongroup.com');
        System.runAs(tashaUser){    
        	KAMTasha  = createKAMProfile(tashaUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            KAMTasha = [SELECT Name FROM KAM_Profile__C Where ID=: KAMTasha.ID];
        }
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole3','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            
            Messaging.InboundEmail email = new Messaging.InboundEmail();
            Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
            
            KAMDylan = [SELECT Name FROM KAM_Profile__C Where ID=: KAMDylan.ID];
            
            email.subject = 'Test  Contact';
            email.plainTextBody = 'This is a test email'+KAMDylan.Name+''+KAMTasha.Name;
            email.toAddresses= new List<String>();
            email.toAddresses.Add('tasha.attard@betssongroup.com');
            email.fromAddress = 'loyalty-a@racebets.com';
            email.htmlBody = '<!DOCTYPE html><html></html>';
            
            List<Task> tasksOld = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
            System.assertEquals(0, tasksOld.size());

            CreateKAMEmailTasks.handleInboundEmail(email,env);
            
            List<Task> tasksNew = [SELECT ID FROM Task WHERE OwnerId =: dylanUser.ID];
            System.assertEquals(1, tasksNew.size());
            
            tasksNew = [SELECT ID FROM Task WHERE OwnerId =: tashaUser.ID];
            System.assertEquals(0, tasksNew.size());

        }  
    }
}