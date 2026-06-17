@isTest(SeeAllData=true)    
public class TestRemoveInactiveCampaignMembers {
        static testMethod void TestNoPersonalContact() {
            string campaignrecordId = [SELECT Id FROM RecordType WHERE Name ='VIP Campaigns' LIMIT 1].Id;
            string campaignmembersId = [SELECT Id FROM RecordType WHERE Name = 'VIP Campaign Members' LIMIT 1].Id;
            Date todaysdate = Date.today(); 
            
            Contact con = [ SELECT Id FROM Contact WHERE Id = '0032400001HzZogAAF'];
            Contact con2 = [SELECT Id FROM Contact WHERE Id= '0032400001HzbLXAAZ'];
            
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
            c.IsActive = true;
            c.CampaignMemberRecordTypeId = campaignmembersId;
            insert c;
              
            CampaignMember cm = new CampaignMember();
            cm.ContactId = '0032400001HzZogAAF';
            cm.CampaignId = c.Id;
            insert cm;
            
            CampaignMember cm2 = new CampaignMember();
            cm2.ContactId = '0032400001HzbLXAAZ';
            cm2.CampaignId = c.Id;
            insert cm2;
            
            CampaignMember cm3 = new CampaignMember();
            cm3.ContactId = '0032400001HzZq1AAF';
            cm3.CampaignId = c.Id;
            insert cm3;
            
            con.Accept_Personal_Contact__c = 'No';
            update con;
            
            con2.User_Account_Status__c = 'Frozen';
            update con2;
            
            RemoveInactiveCampaignMembers.removeCampaignMember(New ID[]{con.Id});
            RemoveInactiveCampaignMembers.removeCampaignMember(New ID[]{con2.Id});
            
            List<CampaignMember> cmresult = [SELECT Id FROM CampaignMember WHERE ContactId = '0032400001HzZogAAF' AND CampaignId = :c.Id];
            List<CampaignMember> cm2result  = [SELECT Id FROM CampaignMember WHERE ContactId = '0032400001HzbLXAAZ' AND CampaignId = :c.Id];
           
            System.AssertEquals(cmresult.size(), 0);  
            System.AssertEquals(cm2result.size(), 0);
            
        }
    
}