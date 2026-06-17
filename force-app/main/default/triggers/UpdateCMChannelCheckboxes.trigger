/*
* Trigger: Update of Campaign Member
* Action: 
*   1. Update Checkboxes based on Status (SMS/Call/Email)
*   2. Create Task for each campaign member whose status was updated
*/
trigger UpdateCMChannelCheckboxes on CampaignMember (before update) {
    List<Task> tasklist = new List<Task>();
    
    for (CampaignMember cm : Trigger.new){
        CampaignMember oldCM = Trigger.oldMap.get(cm.ID);
        
        if ((oldCM.Status != cm.Status) && (cm.Status=='Called'|| cm.Status=='Email Sent' || cm.Status=='SMS Sent')){
            string channel ='';
            string subjecttopic ='';
            if (cm.Status == 'Called'){
                cm.Call__c = true; 
                channel = 'Phone';
                subjecttopic = 'customer was called in relation to the campaign.';
            }else if(cm.Status == 'Email Sent'){
                cm.Email__c = true;
                channel = 'Email';
                subjecttopic = 'Customer was sent an email in relation to the campaign.';
            }else if (cm.Status == 'SMS Sent'){
                cm.SMS__c = true;   
                channel = 'SMS';
                subjecttopic = 'Customer was sent an SMS in relation to the campaign.';
            }
            
            

            Task t = new Task();
            t.WhoId = cm.ContactId;
            t.Priority = 'Normal';
            t.Status = 'Completed';
            t.Channel__c = channel;
            t.Subject= 'Campaign Communication: '+ subjecttopic;
            t.Source_Platform__c = 'Salesforce';
            t.Source_Medium__c = 'ApexClass';
            t.Source_Name__c = 'MarketingEmail';
            t.Communication_Type__c = 'Outbound';
            t.Completed_Date__c = Datetime.now();
            t.RecordTypeId = '01224000000gRvbAAE';
            t.OwnerId = cm.LastModifiedById;
            t.Source_User__c = 'KAM';
            t.Owner_ID__c = cm.LastModifiedById;
            t.WhatId = cm.CampaignId;
            t.ActivityDate = Date.today();
            t.Brand__c  = cm.Brand__c;
            t.Feedback__c = cm.Feedback__c;
            t.Type__c = cm.Type__c;
            tasklist.add(t);
            
            cm.Status = 'Awaiting Response';
                        
        }
    }
    insert tasklist;
}