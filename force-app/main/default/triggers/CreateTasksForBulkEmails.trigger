trigger CreateTasksForBulkEmails on Bulk_Email__c (after insert) {   
      for (Bulk_Email__c be : Trigger.new){
        
        List<Task> tasks = new List<Task>();
        string recordtypeid;
        
        try{
            recordtypeid = [SELECT id FROM RecordType WHERE Name ='Communication Task' LIMIT 1].Id;
                
            string[] maillisting = be.Mailing_List__c.split('\n');
            string SOQL_Emails = '';
            
            for (string s : maillisting){
                string emailsquote = '\'' + s.remove('\r').remove(',').remove(';').remove(' ')+ '\'' ;
                if (SOQL_Emails!='') {SOQL_Emails += ',';}
                SOQL_Emails += emailsquote;
            }
            
            System.debug(SOQL_Emails);
            List<Contact> contact = database.query('SELECT Id, AccountId, Email, Brand_Name__c FROM Contact WHERE Email in ('+SOQL_Emails+') AND Brand_Name__c =\''+be.Brand__c + '\'');
        
            if (contact.size()>0){    
                for (Contact c : contact){
                    Task t = new Task();
                    t.WhoId =  c.Id;
                    t.Priority = 'Normal';
                    t.Status = 'Completed';
                    t.Subject = 'Bulk Email: ' + be.Name;
                    t.Source_Platform__c = 'Salesforce';
                    t.Source_Medium__c = 'Manual'; 
                    t.Source_Name__c = 'Mass Email';
                    t.Channel__c = 'Email'; 
                    t.Communication_Type__c = 'Outbound';
                    t.Completed_Date__c = Datetime.now();
                    t.RecordTypeId = recordtypeid;
                    t.OwnerId = be.User__c;
                    t.Source_User__c = 'KAM';
                    t.Brand__c = be.Brand__c;
                    t.WhatId = c.AccountId;
                    t.Description = be.Description__c;
                    t.ActivityDate = Date.today();
                    t.Feedback__c = be.Feedback__c;
                    t.Type__c = be.Type__c;
                    tasks.add(t);
                }
            }   
           
            insert tasks; 
        
          }  
        catch(Exception e){
            System.debug('The following exception has occurred: '+ e.getMessage());
        }
    }
}