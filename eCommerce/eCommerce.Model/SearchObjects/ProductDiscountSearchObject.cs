using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.SearchObjects
{
    public class ProductDiscountSearchObject : BaseSearchObject
    {
        public DateTime? DiscountDate { get; set; }
    }
}
