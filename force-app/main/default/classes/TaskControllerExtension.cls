public class TaskControllerExtension {
    private final Task task;
    
    public TaskControllerExtension(ApexPages.StandardController stdcontroller){
    	this.task = (Task)stdcontroller.getRecord();
    }
    
    public String getEmailBody(){ 		
 		try{
 			Attachment a = [SELECT Id, Name, Body, ContentType, ParentId FROM Attachment WHERE ContentType = 'text/html' AND Id = :task.Email_Attachment_Id__c];
 			return a.Body.ToString();
 			
 		}
 		catch (Exception e){
 			return 'No Email to show.';
 		}
   	
     	return '';
    }
    
}