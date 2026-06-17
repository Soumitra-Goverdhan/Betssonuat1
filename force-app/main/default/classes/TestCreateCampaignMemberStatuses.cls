@istest(SeeAllData = true)
public class TestCreateCampaignMemberStatuses {
    
    static testmethod void testCreateCampaignMemberStatuses(){
             Campaign c = new Campaign(RecordTypeId = '01224000000gTJXAA2',CampaignMemberRecordTypeId='01224000000gTJYAA2', Campaign_Owner__c='VIP KAM', Name='Test1', Campaign_Reference_Name__c='TashaTest12323082018', StartDate=date.today(), EndDate=date.today()+4, Expected_Upsell_Date__c=date.today()+2, Type='Survey', Target_Life_Cycle__c='Save', Category__c='Casino', Description='ABC' );
             insert c;

    }
}