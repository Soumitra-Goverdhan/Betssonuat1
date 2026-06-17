@isTest
private class TestTaskControllerExtension {
    
    public static User createUser(String alias, String FirstName, String lastName, String email,String DeveloperName, Boolean IntroductionNotification, Boolean ExclusionNotification, String username){
        
        Profile p = [Select Id from Profile where Name=:'System Administrator'];
        UserRole r = new UserRole(DeveloperName = DeveloperName, Name = 'MyCustomRole');
		insert r;
        
        User u = new User(UserRoleId = r.Id, Alias = alias, Email=email,EmailEncodingKey='UTF-8',FirstName = FirstName, LastName=lastName, LanguageLocaleKey='en_US', LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', UserName=username, Receive_Introduction_Notification__c = IntroductionNotification, Receive_Exit_Self_Exclusion_Notification__c = ExclusionNotification);
        insert u;
        return u;
    }
    
	@isTest
    public static void TestTaskControllerExt1() {
        
        Test.startTest();
        
        User u = new User();
        
        u = createUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testclass@betssongroup.com');
        
        System.runAs(u){
                                    
           Task newTask = new Task();           
           newTask.Subject = 'TestTask';
           newTask.OwnerId = u.id;
           insert newTask;      
           
           Attachment attach = new Attachment();
           attach.OwnerId = u.id;
           attach.Name = 'test.html';           
           attach.Body = Blob.valueof('<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph.</p></body></html>');
           attach.ParentId = newTask.Id;
           attach.ContentType = 'text/html';
           insert attach;
           
           newTask.Email_Attachment_Id__c = attach.Id;
           update newTask;
           
           ApexPages.StandardController sc = new ApexPages.StandardController(newTask);
           TaskControllerExtension t = new TaskControllerExtension(sc);
           System.assertEquals(t.getEmailBody(), '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph.</p></body></html>' );      
           Test.StopTest();
        }
    }
    
    @isTest
    public static void TestTaskControllerExt2() {    
        Test.startTest();
        
        User u = new User();
        
        u = createUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testclass@betssongroup.com');
        
        System.runAs(u){
           Task newTask = new Task();           
           newTask.Subject = 'TestTask';
           newTask.OwnerId = u.id;
           insert newTask;                      
           
           ApexPages.StandardController sc = new ApexPages.StandardController(newTask);
           TaskControllerExtension t = new TaskControllerExtension(sc);
           System.assertEquals(t.getEmailBody(), 'No Email to show.');      
           Test.StopTest();
        }
    }
    
}