/*
* Trigger: New Campaign
* Action: Add Campaign Member Statuses
* 
*/
trigger CreateCampaignMemberStatuses on Campaign (after insert) {
    List<Campaign> c = new List<Campaign>();
    Map<ID,Set<String>> eCMS = new Map<ID,Set<String>>();
    
    Set<Id> camps = new Set<Id>();
    List<CampaignMemberStatus> cms2Insert = new List<CampaignMemberStatus>();
    List<CampaignMemberStatus> cms2Update = new List<CampaignMemberStatus>();
    
    List<Campaign> campaigns = [SELECT Id, RecordType.Name 
    							FROM Campaign 
    							WHERE Id IN :trigger.new AND ParentID = Null AND (RecordType.Name='VIP Campaigns')];
             
    for(Campaign c : campaigns){
        camps.add(c.Id);
    }

    for(CampaignMemberStatus cms: [Select Id, CampaignId, Label 
    								FROM CampaignMemberStatus 
    								WHERE CampaignId IN :camps]){
            Set<String> elCMS = eCMS.get(cms.CampaignId);
                
            if(null == elCMS){
                elCMS = new Set<String>();
                eCMS.put(cms.CampaignId, elCMS);
            }

			if(cms.Label=='Open'){
				cms.isDefault=true;
				cms2Update.add(cms);
			}
    }
                
    // add new statuses
    String[] statusList = new String[]{'Called', 'Email Sent', 'SMS Sent', 'Awaiting Response', 'Sent'};
                
    Integer sortorder =3;
    for(Integer i=0; i<statusList.size(); i++){
        CampaignMemberStatus cmcreate  = new CampaignMemberStatus(CampaignId=campaigns[0].Id, HasResponded=false, Label=statusList[i], SortOrder=sortorder);
			if(cmcreate.Label !=null){
				if(eCMS.get(campaigns[0].Id) == null || !eCMS.get(campaigns[0].Id).contains(cmcreate.Label)){
            		cms2Insert.add(cmcreate);
       			}
			}
        
        sortorder++;
    }

    insert cms2Insert;
	update cms2Update;
  }