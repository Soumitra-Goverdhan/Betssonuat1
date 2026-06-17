global class OffBoardingNotifications implements Schedulable{
    
    // to run quarterly
    // System.schedule('OffBoarding Job', '0 0 7 1 JAN,APR,JUL,OCT ? *', new OffBoardingNotifications()); 
    
    public static String CRON_EXP = '0 0 7 1 JAN,APR,JUL,OCT ? *';
       
    global void execute(SchedulableContext sc){ 
        createNewTasks();
    }
    
    public void createNewTasks(){
        List<Task> tasksWarning = new List<Task>();
        List<Task> tasksThreat = new List<Task>();
        
        List<Contact> con = new List<Contact>();
        
        string recordtypeid;
        
          // get record type ID  
        try{
            recordtypeid = [SELECT id FROM RecordType WHERE Name ='VIP Standard Tasks' LIMIT 1].Id;
        }
        catch(Exception e){
            System.debug('The following exception has occurred: '+ e.getMessage());
        }
        
        system.debug('Record Type Id = ' + recordtypeid);
        
        try{            
            //THREAT
            for (Contact c: [SELECT Id, Name, OwnerId, Brand_Name__c, Owner.Receive_Offboarding_Notification__c,  KAM_Status__c, AccountId FROM Contact WHERE KAM_Status__c = 'Threat' AND Accept_Personal_Contact__c != 'No' AND User_Account_Status__c='Active' ] ){
				if(c.Owner.Receive_Offboarding_Notification__c){
	                Task t = new Task();
	                t.WhoId = c.Id;
	                t.RecordTypeId = recordtypeid;
	                t.Priority = 'High';            
	                t.Status = 'Open';
	                t.Category__c = 'OffBoarding';
	                t.Subject = c.Name + ' has been removed from portfolio.';
	                t.Description = 'This is an automated task.';
	                t.OwnerId = c.OwnerId;      
	                t.Brand__c = c.Brand_Name__c;
	                t.WhatId = c.AccountId;
	                system.debug('Contact Id ' + c.Id);
	                tasksThreat.add(t);     
				}         
                
            }
            
            insert tasksThreat;     

            //WARNING           
            
            for (Contact c : [SELECT Id, Name, OwnerId, Brand_Name__c, Owner.Receive_Offboarding_Review_Notification__c, KAM_Status__c, AccountId FROM Contact WHERE KAM_Status__c = 'Warning' AND Accept_Personal_Contact__c != 'No' AND User_Account_Status__c='Active'] ){
				if(c.Owner.Receive_Offboarding_Review_Notification__c){
	                Task t = new Task();
	                t.WhoId = c.Id;
	                t.RecordTypeId = recordtypeid;
	                t.Priority = 'High';            
	                t.Status = 'Open';
	                t.Category__c = 'OffBoarding Review';
	                t.Subject = c.Name + ' has begun the OffBoarding process.';
	                t.Description = 'This is an automated task.';
	                t.OwnerId = c.OwnerId;  
	                t.Brand__c = c.Brand_Name__c;
	                t.WhatId = c.AccountId; 
	                tasksWarning.add(t);    
				}    
            }
            
            insert tasksWarning;        
            
        }
        catch(Exception e){
            System.debug('No offboarding contacts in this quarter!');
        }
        
    }
    
}