public class BulkEmailCampaigns {
 
   @InvocableMethod
   public static void CampaignMembersUpdate(List<ID> bulkEmailId){
   	 
     try{
     	List<Bulk_Email__c> belist = [SELECT Mailing_List__c, Name FROM Bulk_Email__c WHERE Id in :bulkEmailId];
     	Bulk_Email__c be = belist[0];
     	
     	System.debug(be.Id);
     	
     	List<CampaignMember> updatemember = new List<CampaignMember>();
     	
     	string[] maillisting = be.Mailing_List__c.split('\n');
     	String SOQL_Emails = '';
     	
     	for (string s : maillisting){
     		String emailsquote = '\'' + s.replace('\r', '')+ '\'' ;
     		if (SOQL_Emails!='') {SOQL_Emails += ',';}
     		SOQL_Emails += emailsquote;
     	}
     	
     	string campaignreferencename = be.Name.split(':')[0];
     	campaignreferencename = campaignreferencename.substring(0, campaignreferencename.length());
     	System.debug(campaignreferencename);
     	
     	Campaign campaign = [Select Id FROM Campaign WHERE Campaign_Reference_Name__c = :campaignreferencename];
     	System.debug(campaign.Id);
     	//AND CampaignId =' + campaign.Id
     	List<CampaignMember> c = database.query('SELECT Id, Email__c FROM CampaignMember WHERE Email in ('+SOQL_Emails+') AND CampaignId =\''+campaign.Id + '\'');
     	System.debug(c.size());
     	
     	if (c.size()>0){
     		for (CampaignMember member : c){
     			member.Email__c = true;
				updatemember.add(member);
     		}
     	}
     	
     	update updatemember;
     	
     }
     catch(Exception ex){
     	
     }
   }
}