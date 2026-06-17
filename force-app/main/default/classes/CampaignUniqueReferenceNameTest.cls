@isTest
public class CampaignUniqueReferenceNameTest {

    public static testMethod void testCampaignReferenceName() {
        
        try{
            Campaign camp1 = new Campaign(Name = 'Test1', Campaign_Reference_Name__c = 'Test101', IsActive = true, StartDate = Date.today(), EndDate = Date.today().addDays(3), Expected_Upsell_Date__c = Date.today().addDays(1),Type = 'Survey',Target_Life_Cycle__c = 'Save',Category__c= 'Seasonal',Description = 'This is a test campaign',  RecordTypeId = '01224000000gTJXAA2');
            insert camp1;
            
            Campaign camp2 = new Campaign(Name = 'Test2', Campaign_Reference_Name__c ='Test101', IsActive = true, StartDate = Date.today(), EndDate = Date.today().addDays(3), Expected_Upsell_Date__c = Date.today().addDays(1),Type = 'Survey',Target_Life_Cycle__c = 'Save',Category__c= 'Seasonal',Description = 'This is a test campaign',  RecordTypeId = '01224000000gTJXAA2');
            insert camp2;
        }
        catch(Exception e){
            Boolean expectedExceptionThrown = e.getMessage().contains('Duplicate Campaign Reference Name found!')? true : false;
            System.AssertEquals(expectedExceptionThrown, true);
        }
            

    }
}