public class RemoveInactiveCampaignMembers {
	
	@InvocableMethod
	public static void removeCampaignMember(List<ID> contactId){
		
		List<CampaignMember> removecm = new List<CampaignMember>();
		try{
			
			List<Contact> c = [SELECT Id FROM Contact WHERE Id in :contactId];
			Contact con = c[0];
			
			List<CampaignMember> cm = [SELECT Id FROM CampaignMember WHERE ContactId = :con.Id AND CampaignId IN (SELECT Id FROM Campaign WHERE Status != 'Completed' AND IsActive = true AND RecordType.Name ='VIP Campaigns')];
			
			if (cm.size() <= 0)
				return; 
			
			System.debug(cm);
			delete cm;			
			
		}catch(Exception e){
			
		}
	}
    
}