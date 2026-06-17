@isTest(SeeAllData=true)
public class MerchandisingBudgetExtensionTest {
    static testMethod void validateMerchandisingBudgetExtension(){
        Budget__c bud= new Budget__c(Allocated__c=100, Available__c=100, Key_Account_Manager__c='0051o00000AAB9FAAX',Opening_Budget__c=10,PO_Number__c='dsad',Project_Codes__c='fsdfds',Remaining__c=100,Used__c=10,Date_assigned__c= Date.today());
		insert bud;
        Budget__c bud2= new Budget__c(Allocated__c=100, Available__c=100, Key_Account_Manager__c='00524000007TYghAAG',Opening_Budget__c=10,PO_Number__c='dsad',Project_Codes__c='fsdfds',Remaining__c=100,Used__c=10,Date_assigned__c= Date.today());
		insert bud2;
        Setting__c setting= new Setting__c(Name='Main', MerchApproval__c=true, GiftApproval__c=true, approvalTreshold__c=30,orderEmail__c='kelly.steer@imovo.com.mt',minOrderEmail__c='kelly.steer@imovo.com.mt',kambudget__c=20,update_stock_Levels__c='kelly.steer@imovo.com.mt');
    	insert setting;
        budget__c b= new budget__c(Name='test', date_assigned__c=date.today(), remaining__c=500, Key_Account_Manager__c='0051o00000AAB9FAAX');
        MerchandisingBudgetExtension con= new MerchandisingBudgetExtension(new ApexPages.StandardController(b));
	 	PageReference pg= con.updateAll();
        PageReference pg2= con.resetAll();
        PageReference pg3= con.viewBudget();
        PageReference pg4= con.back();
    }
}