trigger CampaignUniqueReferenceName on Campaign (before insert, before update) {
    for(Campaign c : Trigger.new){
    	Integer campaignCnt = [SELECT Count() FROM Campaign WHERE Campaign_Reference_Name__c = :c.Campaign_Reference_Name__c];
    	if (campaignCnt > 0 && c.Id != null )
    		c.addError('Duplicate Campaign Reference Name found!');
    }
}