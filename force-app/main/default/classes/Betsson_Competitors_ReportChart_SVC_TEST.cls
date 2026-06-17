@isTest
Public With Sharing  class Betsson_Competitors_ReportChart_SVC_TEST {
     @isTest
    public static void test_getCombinedChartPayloadKAM(){
        
        Test.startTest();
        
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c(); 
        
        User dylanUser = Betsson_TEST_Utilities.createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            countryMalta = Betsson_TEST_Utilities.createCountry('Malta','MT');
            brandRaceBets =Betsson_TEST_Utilities.createBrand('Racebets',null);
            
            KAMDylan  =Betsson_TEST_Utilities.createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,True,True);
            
            KAM_Profile_Country__c KAMDylanCountry = Betsson_TEST_Utilities.createKAMProfileCountry(KAMDylan, countryMalta);
            KAM_Profile_Brand__c KAMDylanBrand =Betsson_TEST_Utilities.createKAMProfileBrand(KAMDylan, brandRaceBets);
            Brand_Market_Assignment__c bmaDylan =Betsson_TEST_Utilities.createBrandMarketAssignment(KAMDylan.ID, countryMalta, brandRaceBets);
        }
        
        Betsson_TEST_Utilities.customSettings_CentralCRM();
        Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
        User t_ccrm = new User(Id=ccrm_settings.UserID__c);
        Contact c = new Contact();
        
        System.runAs(t_ccrm){
             Account a1 = Betsson_TEST_Utilities.createAccount('Tester',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
             c = Betsson_TEST_Utilities.createContact('Agius1',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'VIP_Diamond','VIP_Diamond',a1);
        }
        
                
        Test.stopTest();
    }
    
    static testmethod void test_getCombinedChartPayload() {
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','MyCustomRole2',true,true,'xx.yyy.testcla11ss@betssongroup.com');
        insert u1;
        System.runAs(u1){ 
            List<Contact> cons=new List<Contact>(); 
            cons.add(new Contact(FirstName='Test', LastName='Contact1',Value_Segment__c='VIP',customerGuid__c='VIP_Contact1'));
            cons.add(new Contact(FirstName='Test', LastName='Contact2',Value_Segment__c='VIP_KeyAccount',customerGuid__c='VIP_KeyAccount_Contact2'));
            insert cons;
           
        Date fromDate = Date.today().addDays(-10);
        Date toDate = Date.today();

        
        Map<String, Object> payload = Betsson_Competitors_ReportChart_SVC.getCombinedChartPayload(fromDate,toDate,'SystemModstamp', null);
        
        }
    }

    public static Account createAccount() {
        Account acc = new Account(
            Name = 'Test Account',
            Are_you_playing_exclusively_with_us__c = 'Yes',
            Loyalty_Provided_Filled_In__c = true,
            Comments_on_Used_Competitors__c = 'Some comments',
            Other_Competitor__c = 'PartyCasino',
            Other_Reasons_for_using_Competitors__c = 'Pricing',
            Wallet_share_with_competitor_for_product__c = '50',
            Wallet_share_with_competitor_for_service__c = '30',
            Wallet_share_with_competitor__c = '40',
            VIP_Service_at_competitor__c = 'PokerStars',
            Reason_for_Competitors_Used__c = 'other'
        );
        insert acc;
        return acc;
    }

    public static Brand__c createBrand() {
        Brand__c brand = new Brand__c(Name = 'Betsson');
        insert brand;
        return brand;
    }

    public static Contact createContact(String firstName, String lastName, Brand__c brand, Boolean isManaged, String email, Id recordTypeId, Account acc, Id kamProfileId) {
        Contact contact = new Contact(
            FirstName = firstName,
            LastName = lastName,
            Brand_Name__c = brand.Id,
            Is_Managed__c = isManaged,
            Email = email,
            RecordTypeId = recordTypeId,
            AccountId = acc.Id,
            Accept_Personal_Contact__c = 'Yes',
            KAM_Profile__c = kamProfileId
        );
        insert contact;
        return contact;
    }
}