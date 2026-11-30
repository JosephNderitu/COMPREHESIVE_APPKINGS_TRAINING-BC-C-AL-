namespace StudentPortal.Models.Bc;

// BC wraps every list in { "value": [ ... ] }
public class ODataList<T>
{
    public List<T> Value { get; set; } = new();
}