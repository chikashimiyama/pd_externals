/* code by Chikashi Miyama 2009 */

#include "m_pd.h"
#ifdef _MSC_VER
#pragma warning( disable : 4244 )
#pragma warning( disable : 4305 )
#endif

/* ----------------------------- gate ----------------------------- */
static t_class *gate_class;

typedef struct _gate
{
    t_object x_obj;
    t_int x_i;
    t_float x_f;
} t_gate;

static void *gate_new(t_symbol *s, int argc, t_atom *argv)
{
    (void)s;
	int i;
	t_gate *x = (t_gate *)pd_new(gate_class);
    x->x_f = 0;

    if (argc > 1) post("gate~: extra arguments ignored");
	x->x_i = argc > 0 ? atom_getintarg(0, argc, argv) : 1;
	if (x->x_i < 1)
	{
		post("gate~: number of outlets must be at least 1, using 1");
		x->x_i = 1;
	}

	inlet_new(&x->x_obj, &x->x_obj.ob_pd, &s_signal, &s_signal);
	for(i = 0;i < x->x_i; i++){
		outlet_new(&x->x_obj, &s_signal);
	}
	return (x);
}

t_int *gate_perform(t_int *w)
{
	int numout, index, i,j,  n ;
	t_sample *out;
	t_gate *x = (t_gate *)(w[1]);
    n = (int)(w[2]);
    t_sample *in1 = (t_sample *)(w[3]);
    t_sample *in2 = (t_sample *)(w[4]);
	numout = x->x_i;
	
	for(i = 0; i< n; i++) // vector one by one
	{
		// read both inputs before writing: Pd may reuse an input buffer as an output
		const t_sample select = *(in1+i);
		const t_sample value = *(in2+i);
		index = (int)select;
		if(index > numout) index = numout;
		else if(index < 0 ) index = 0;
		index--;
		for(j = numout-1; j >= 0 ; j--) // outlet one by one
		{
			out = (t_sample*)(w[5+j]);
			if(j == index)
				*(out+i) = value;
			else
				*(out+i) = 0.0f;
		}
	}
	return (w+5+numout);
}


static void gate_dsp(t_gate *x, t_signal **sp)
{
	// arguments: t_gate, vector size, left inlet, right inlet, one per outlet
	const int numout = (int)x->x_i;
	const int numargs = numout + 4;
	t_int *args = (t_int *)getbytes(numargs * sizeof(t_int));
	int i;

	args[0] = (t_int)x;
	args[1] = (t_int)sp[0]->s_n;
	args[2] = (t_int)sp[0]->s_vec;
	args[3] = (t_int)sp[1]->s_vec;
	for(i = 0; i < numout; i++)
	{
		args[4 + i] = (t_int)sp[2 + i]->s_vec;
	}
	dsp_addv(gate_perform, numargs, args);
	freebytes(args, numargs * sizeof(t_int));
}


void gate_tilde_setup(void)
{
    gate_class = class_new(gensym("gate~"), (t_newmethod)gate_new, 0, sizeof(t_gate), 0, A_GIMME, 0);
    class_addmethod(gate_class, (t_method)gate_dsp, gensym("dsp"), 0);
    CLASS_MAINSIGNALIN(gate_class, t_gate, x_f);
    class_sethelpsymbol(gate_class, gensym("sigbinops"));

}
