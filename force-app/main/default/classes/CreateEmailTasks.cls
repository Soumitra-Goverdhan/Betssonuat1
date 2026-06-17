/**
 * Email services are automated processes that use Apex classes
 * to process the contents, headers, and attachments of inbound
 * email.
 */
global class CreateEmailTasks implements Messaging.InboundEmailHandler {
    
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
       Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
        
       string ownerid = '';
            
       string hostname = System.URL.getSalesforceBaseURL().getHost();
       string[] splitemail = (email.fromAddress).split('@');

       string domainname = splitemail[1];
       System.debug(domainname);
           
       List<Task> t = new List<Task>();
       string recordtypeid;
         
        // get record type ID  
        try{
            recordtypeid = [SELECT id FROM RecordType WHERE Name ='Communication Task' LIMIT 1].Id;
        }
        catch(Exception e){
            System.debug('The following exception has occurred: '+ e.getMessage());
        }
        
    
        for(String emailadd: email.toAddresses){
            
            //get contact record           
            try{
                Contact vCon = [SELECT Id, Brand_Name__c, OwnerId, AccountId FROM Contact WHERE Brand_Name__c IN (SELECT Brand__c FROM Brand_Email__c WHERE Email_Domain__c = :domainname) AND Email= :emailadd LIMIT 1];
                ownerid = vCon.OwnerId;
                Task newTask = new Task();
                System.debug('Contact exists ' + emailadd); 
                //attach task 
                newTask.WhoId =  vCon.Id;
                newTask.Priority = 'Normal';
                newTask.Status = 'Completed';
                newTask.Subject = email.subject;
                newTask.Source_Platform__c = 'Salesforce';
                newTask.Source_Medium__c = 'ApexClass'; 
                newTask.Source_Name__c = 'MarketingEmail';
                newTask.Source_ID__c = email.messageId; 
                newTask.Channel__c = 'Email'; 
                newTask.Communication_Type__c = 'Outbound';
                newTask.Completed_Date__c = Datetime.now();
                newTask.RecordTypeId = recordtypeid;
                newTask.OwnerId = ownerid;
                newTask.Source_User__c = 'KAM';
                newTask.Brand__c = vCon.Brand_Name__c;
                newTask.Owner_ID__c = OwnerId;
                newTask.FromEmailAddress__c = email.fromAddress;
                newTask.WhatId = vCon.AccountId;
                newTask.ActivityDate = Date.today();
                t.add(newTask);
                    
            }
            catch(Exception e){
                string brand = '';
               try{
                ownerid = [SELECT Id FROM User WHERE Email = 'centralcrm.noreply@betssongroup.com'].Id;
               }
               catch(Exception ex){
                ownerid = UserInfo.getUserId();
               }
               
               try{
                    brand = [SELECT Brand__c FROM Brand_Email__c WHERE Email_Domain__c = :domainname LIMIT 1].Brand__c;
               }
               catch(Exception ex){
                    brand = null;
               }               
                                    
                Task newTask = new Task();           
                // attach task
                newTask.Description =  'Note: \n Contact does not exist in Salesforce. \n Email received from address: ' +emailadd+ '. Create the Contact and assign appropriately. Set Task to Completed on completion. \n\n Refer to '+ email.subject +'.html in the attachment area below to view the full email.';    
                newTask.Priority = 'Normal';
                newTask.Status = 'Open';
                newTask.Subject = email.subject;
                newTask.OwnerId = ownerid;
                newTask.Source_Platform__c = 'Salesforce';
                newTask.Source_Medium__c = 'ApexClass'; 
                newTask.Source_Name__c = 'MarketingEmail';
                newTask.Source_ID__c = email.messageId; 
                newTask.Channel__c = 'Email'; 
                newTask.Communication_Type__c = 'Outbound';
                newTask.Completed_Date__c =  Datetime.now();
                newTask.RecordTypeId = recordtypeid;
                newTask.Source_User__c = 'KAM';
                newTask.Brand__c = brand;
                newTask.FromEmailAddress__c = email.fromAddress;
                newTask.ActivityDate = Date.today();
                t.add(newTask);
                    
            } 
        }        
        System.debug('Tasks Count' + t.size());
        insert t;   
       
        for (Task task : t){
            String emailhtml = email.htmlBody;
               
            if(email.binaryAttachments != null){
              
                for (Messaging.Inboundemail.BinaryAttachment battach : email.binaryAttachments){
                  Attachment attach = new Attachment();
                  attach.Name = battach.fileName;
                  attach.Body = battach.body;
                  attach.ParentId = task.Id;
                  attach.OwnerId = task.OwnerId;      
                  insert attach;
                                
                    if(emailhtml.contains(battach.fileName)){
                    
                        Integer startreplaceindex = emailhtml.indexOf('cid:'+battach.fileName+'@');
                        Integer endreplaceindex = -1;
                                          
                        if (startreplaceindex !=-1){
                            endreplaceindex = emailhtml.indexOf('\"',startreplaceindex);        
                        }
                        
                        if (startreplaceindex !=-1 && endreplaceindex !=-1){
                            string replacestring = emailhtml.substring(startreplaceindex,endreplaceindex);
                            System.debug(replacestring);
                            
                            emailhtml = emailhtml.replace(replacestring, 'https://'+hostname+'/servlet/servlet.FileDownload?file='+attach.Id);
                        }
                    }
                } 
            }
                      
            if (email.textAttachments !=null){ 
                for (Messaging.Inboundemail.TextAttachment tattach : email.textAttachments){
                      
                      Attachment attach = new Attachment();
                      attach.Name = tattach.fileName;
                      attach.Body = Blob.valueof(tattach.body); //base64
                      attach.ParentId = task.Id;
                      attach.OwnerId= task.OwnerId;
                      
                      insert attach;
                 
                  }
            }
    
            Attachment attach = new Attachment();
            attach.OwnerId = task.OwnerId;
            attach.Name = email.subject +'.html';           
            attach.Body = Blob.valueof(emailhtml);
            attach.ParentId = task.Id;
            attach.ContentType = 'text/html';
            insert attach;
            
            Task updateTask = [SELECT Email_Attachment_Id__c FROM Task WHERE Id = :task.Id];
            updateTask.Email_Attachment_Id__c = attach.Id; 
            update updateTask;
            

        }
       result.success = true;  
       return result;
    }
}