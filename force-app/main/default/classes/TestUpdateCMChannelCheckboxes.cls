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
@IsTest
private class TestUpdateCMChannelCheckboxes {
    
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

    @isTest
    public static void TestUpdateCMChannelCheckboxes() {
    	Campaign c = new Campaign(RecordTypeId = '01224000000gTJXAA2',CampaignMemberRecordTypeId='01224000000gTJYAA2', Campaign_Owner__c='VIP KAM', Name='Test1', Campaign_Reference_Name__c='TashaTest123230820182', StartDate=date.today(), EndDate=date.today()+4, Expected_Upsell_Date__c=date.today()+2, Type='Survey', Target_Life_Cycle__c='Save', Category__c='Casino', Description='ABC' );
        insert c;
        
        Brand__c b = new Brand__c(
        Name = 'NordicBetTest',
        Brand_ID_Platform__c = '23',
        Acronym__c = 'NBT');
        insert b;
        
        Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
        Contact con = new Contact(FirstName='Claire', LastName='Schembri',  RecordTypeId= '01224000001111hAAA', Brand_Name__c = b.Id, Value_Segment__c = 'VIP', User_Account_Status__c = 'Active', customerGuid__c = 'Test1234_5657',AccountId=a.Id);
        insert con;
        
        CampaignMember cm = new CampaignMember(ContactId = con.id, status='Sent', campaignid = c.id);
        insert cm;
        
        cm.Status = 'Called';
        update cm;
        
        cm.Status = 'Email Sent';
        update cm;
        
        cm.Status = 'SMS Sent';
        update cm;
    }
}