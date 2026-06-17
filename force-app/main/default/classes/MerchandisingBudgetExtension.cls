public class MerchandisingBudgetExtension {
    
    public List<User> kamList { get; set; }
    public List<MOrder__c> kamOrders { get; set; }
    public List<Budget__c> budgetList { get; set; }
    public Decimal totalRemaining { get; set; }
    public Decimal totalUsed { get; set; }
    public Decimal totalTotal { get; set; }
    public Decimal totalAllocated { get; set; }
    //public String commitClass {get; set;}
    public String errormsg { get; set; }
    public Budget__c budget { get; set; }
    public String id {
        get;
        set {
            id = value;
        }
    }
     public Id KAM {
        get;
        set {
            KAM = value;
        }
    }
    
    public MerchandisingBudgetExtension(ApexPages.StandardController controller){
        String budgetId=ApexPages.currentPage().getParameters().get('id');
        if(budgetId!=null)
        {
            budget=[SELECT Date_assigned__c, PO_number__c, project_Codes__c, Allocated__c, Available__c, Remaining__c, Used__c, Total__c, Opening_Budget__c ,
                                      Key_Account_Manager__r.Name, Key_Account_Manager__r.Country, Key_Account_Manager__r.Id,name,notes__c  
                                      FROM Budget__c
                                      WHERE Id=:budgetId];
            kamorders=[Select Customer__c, createdDate,Shipping_Address__c, Status__c,Total__c, KAM__c, Name from MOrder__c where KAM__c=:budget.Key_Account_Manager__r.Id  ORDER BY createdDate DESC];

        }

        
        kamList = getKAMs();
        budgetList = new List<Budget__c>();
        
        for (User kam : kamList){
            Budget__c budget = getCurrentBudget(kam);
            
            if (budget.Id != null){
                if (budget.po_number__c == null || budget.Project_Codes__c ==null)
           		{
                   errormsg='One or more PO Numbers/Project Codes are empty! Click on View next to each Budget to update them.'; 
                }
                budgetList.add(budget);
            }            
        }
        
        calculateTotalAllocated();
        calculateTotalTotal();
        calculateTotalUsed();
        calculateTotalRemaining();       
    }    
    
    // updates every KAM budget with allocated amounts
    public PageReference updateAll(){
        for (User kam : kamList){
            Budget__c budget = getCurrentBudget(kam);
            if (budget.Total__c == 0){
                // record opening budget if first time
                budget.Opening_Budget__c = budget.Allocated__c;
            }
            budget.Remaining__c = budget.Remaining__c + budget.Allocated__c;
            budget.Available__c = budget.Available__c + budget.Allocated__c;
            budget.Allocated__c = 0;
            update budget;
        }
        
        // refresh page via referencing
        PageReference budgetsPage = new PageReference('/apex/MerchandisingBudget');
        budgetsPage.setRedirect(true); 
        return budgetsPage;
    }
    
    // resets budgetList with new budgets for all KAMs
    public PageReference resetAll(){
        budgetList = new List<Budget__c>();
        
        for (User kam : kamList){
            Budget__c b = new Budget__c();
            b.Key_Account_Manager__c = kam.Id;
            b.Name = 'Budget for ' + kam.Name + ' @ ' + Date.today().format();
            insert b;
            // simply adding b directly does not work - fetch and add from database instead
            Budget__c budget = getCurrentBudget(kam);
            budgetList.add(budget);
        }
        
        // refresh page via referencing
        PageReference budgetsPage = new PageReference('/apex/MerchandisingBudget');
        budgetsPage.setRedirect(true); 
        return budgetsPage;
    }
    
    // returns a list of KAMs for currently logged manager
    private List<User> getKAMs(){
            List<User> kamList = [SELECT Id, Name 
                                  FROM User 
                                  WHERE ManagerId = :UserInfo.getUserId()];
               
        return kamList;
    }
    
    // returns the current budget for a KAM
    private Budget__c getCurrentBudget(User kam){
        List<Budget__c> budgetList = [SELECT PO_number__c, project_Codes__c, Date_assigned__c, Allocated__c, Available__c, Remaining__c, Used__c, Total__c,
                                      Key_Account_Manager__r.Name, Key_Account_Manager__r.Country, Key_Account_Manager__r.Id  
                                      FROM Budget__c
                                      WHERE Key_Account_Manager__r.Name = :kam.Name
                                      ORDER BY Date_assigned__c DESC];
        if (budgetList.isEmpty()){
            return new Budget__c();
        } else {
            return budgetList.get(0);   
        }                             
    }
    
    public void updateBudget(){
        // id of budget is attached with id variable
        for (Budget__c budget : budgetList){
            if (budget.Id == id){
                System.debug(id);
                update budget;
            }
        }
        
        // re-calculate currently allocated
        calculateTotalAllocated();
        
        // change border to commit
        //commitClass = 'committed';
    }
    
    public void calculateTotalRemaining(){
        Decimal remaining = 0;
        for (Budget__c budget : budgetList){
            remaining += budget.Remaining__c;
        }
        totalRemaining = remaining;
    }
    
    public void calculateTotalUsed(){
        Decimal used = 0;
        for (Budget__c budget : budgetList){
            used += budget.Used__c;
        }
        totalUsed = used;
    }
    
    public void calculateTotalTotal(){
        Decimal total = 0;
        for (Budget__c budget : budgetList){
            total += budget.Total__c;
        }
        totalTotal = total;
    }
    
    public void calculateTotalAllocated(){
        Decimal allocated = 0;
        for (Budget__c budget : budgetList){
            allocated += budget.Allocated__c;
        }
        totalAllocated = allocated;
    }
    
    /**public void unCommitCSS(){
        // change border to uncommitted
        commitClass = 'notcommitted';
    }**/
    
    public PageReference viewBudget(){
        PageReference budgetPage = new PageReference('/apex/KAMBudget?id=' + id);
        budgetPage.setRedirect(true);        
        return budgetPage;        
    }
    
    public PageReference back(){
        PageReference budgetsPage = new PageReference('/apex/MerchandisingBudget');
        budgetsPage.setRedirect(true);        
        return budgetsPage;        
    }
    
    public PageReference saveBudget(){
        system.debug(budget.po_number__c);
        Update budget;
        PageReference budgetsPage = new PageReference('/apex/MerchandisingBudget');
        budgetsPage.setRedirect(true);        
        return budgetsPage;        
    }
    
    
   
}