@istest(SeeAllData = true)
public class TestFileUploader {
    
    static testmethod void testFileUploader(){
    	
    	string campaignrecordId = [SELECT Id FROM RecordType WHERE Name ='VIP Campaigns' LIMIT 1].Id;
        string campaignmembersId = [SELECT Id FROM RecordType WHERE Name = 'VIP Campaign Members' LIMIT 1].Id;
        Date todaysdate = Date.today(); 
        
    	Campaign c = new Campaign();
        c.RecordTypeId = campaignrecordId;
        c.Campaign_Owner__c = 'VIP Lead';
        c.OwnerId = '00524000007TYghAAG';
        c.Campaign_Reference_Name__c = 'Test Campaign';
        c.Name = 'Test Campaign';
        c.Category__c = 'Events';
        c.Sub_Category__c = 'Champions League';
        c.Target_Life_Cycle__c = 'Save';
        c.Description = 'Testing this campaign';
        c.StartDate = todaysdate;
        c.EndDate = todaysdate.addDays(2);
        c.Expected_Upsell_Date__c = todaysdate.addDays(1);
        c.Restrict_to_Accept_Personal_Contact__c = false;
        c.Priority__c = 'Low';
        c.Status = 'In Progress';
        c.Type = 'Informative';
        c.CampaignMemberRecordTypeId = campaignmembersId;
        insert c;
    	 
         ApexPages.StandardController controller = new ApexPages.StandardController(c);
   
    	 StaticResource testdoc = [Select Id,Body from StaticResource where name ='TestCampaignMemberUploadTemplate'];
         FileUploader testUpload = new FileUploader(controller);
         testUpload.contentFile= testdoc.Body;
         testUpload.ReadFile();
         testUpload.getuploadedCMs();
    }
    
    
}