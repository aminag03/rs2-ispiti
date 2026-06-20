using eCommerce.Model.Requests;
using FluentValidation;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services.Validators
{
    public class CartValidator : AbstractValidator<CartUpsertRequest>
    {
        public CartValidator()
        {
            RuleFor(x => x.UserId).GreaterThan(0);
        }
    }
}
